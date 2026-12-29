"""Privacy principles and removal request endpoints."""

from typing import Any, Dict, Optional
from fastapi import APIRouter, Depends, status
from pydantic import BaseModel, Field
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.core.security import get_current_user_optional
from app.models.privacy_request import PrivacyRequest
from app.schemas.common import APIResponse
from app.schemas.saved import PrivacyPolicyRead, PrivacyRemovalRequest
from app.services.audit_service import AuditService

router = APIRouter(prefix="/privacy", tags=["Privacy"])


class PrivacyRequestCreate(BaseModel):
    request_type: str = Field(..., description="correction, removal, privacy_concern, identity_correction")
    target_type: str = Field(..., description="person, source, claim, connection, media")
    target_id: str = Field(..., description="Target record ID or URL identifier")
    description: Optional[str] = None


@router.get("", response_model=APIResponse[PrivacyPolicyRead])
async def get_privacy_policy():
    """Retrieve LinkLens public privacy principles and operational boundaries."""
    policy = PrivacyPolicyRead(
        principles=[
            "Evidence-First: Every claim must be tied to a publicly verifiable source.",
            "Zero Surveillance: No facial recognition, private message access, or clandestine tracking.",
            "Public & Authorized Only: Processes solely public websites or authorized API connections.",
            "Neutrality: Conflicting public sources are preserved without algorithmic bias.",
            "Right to Correction: Individuals can request removal or updates to public records.",
        ],
        allowed_data=[
            "Publicly available website content and blogs",
            "Public developer profiles (GitHub repositories, commits, topics)",
            "Public YouTube channels, video titles, and descriptions",
            "Explicitly published biographical information and organizational affiliations",
        ],
        prohibited_actions=[
            "Facial recognition or biometric processing",
            "Scraping private accounts or circumvention of login walls",
            "Inference of sexual orientation, political opinions, or sensitive private traits",
            "Exposing private phone numbers or private contact details",
            "Real-time geolocation tracking",
        ],
        opt_out_available=True,
        contact_email="privacy@linklens.app",
    )
    return APIResponse(data=policy)


@router.post("/requests", response_model=APIResponse[Dict[str, Any]], status_code=status.HTTP_202_ACCEPTED)
async def submit_privacy_request(
    body: PrivacyRequestCreate,
    user: Optional[Dict[str, Any]] = Depends(get_current_user_optional),
    db: AsyncSession = Depends(get_db),
):
    """Submit a formal privacy, correction, or data removal request."""
    user_id = user.get("sub") if user else None
    req_record = PrivacyRequest(
        request_type=body.request_type,
        user_id=user_id,
        target_type=body.target_type,
        target_id=body.target_id,
        description=body.description,
        status="pending",
    )
    db.add(req_record)
    await db.commit()
    await db.refresh(req_record)

    await AuditService.log_action(
        db,
        action="REMOVAL_REQUESTED",
        user_id=user_id,
        resource_type=body.target_type,
        resource_id=body.target_id,
        metadata={"request_id": req_record.id, "type": body.request_type},
    )

    return APIResponse(
        data={
            "ticket_id": req_record.id,
            "status": "pending_review",
            "message": "Your request has been recorded and routed for review.",
            "request_type": req_record.request_type,
            "created_at": req_record.created_at.isoformat(),
        }
    )


@router.post("/remove-request", response_model=APIResponse[Dict[str, Any]], status_code=status.HTTP_202_ACCEPTED)
async def submit_legacy_removal_request(
    req: PrivacyRemovalRequest,
    user: Optional[Dict[str, Any]] = Depends(get_current_user_optional),
    db: AsyncSession = Depends(get_db),
):
    """Backward compatible removal request endpoint."""
    user_id = user.get("sub") if user else None
    req_record = PrivacyRequest(
        request_type="removal",
        user_id=user_id,
        target_type="person",
        target_id=req.target_identifier,
        description=f"Reason: {req.reason}. Contact: {req.contact_email}",
        status="pending",
    )
    db.add(req_record)
    await db.commit()
    await db.refresh(req_record)

    await AuditService.log_action(
        db,
        action="REMOVAL_REQUESTED",
        user_id=user_id,
        resource_type="person",
        resource_id=req.target_identifier,
        metadata={"ticket_id": req_record.id},
    )

    return APIResponse(
        data={
            "ticket_id": req_record.id,
            "status": "pending_review",
            "message": "Your removal request has been received. Our compliance team will review and process within 48 hours.",
            "target_identifier": req.target_identifier,
        }
    )
