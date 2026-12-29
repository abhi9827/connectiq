"""Report and correction endpoints."""

from typing import Any, Dict, List, Optional
from fastapi import APIRouter, Depends, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.core.security import get_current_user_optional, get_current_user
from app.models.saved import Report
from app.schemas.common import APIResponse
from app.schemas.saved import ReportCreate, ReportRead

router = APIRouter(prefix="/reports", tags=["Reports & Corrections"])


@router.post("", response_model=APIResponse[ReportRead], status_code=status.HTTP_201_CREATED)
async def submit_report(
    req: ReportCreate,
    user: Optional[Dict[str, Any]] = Depends(get_current_user_optional),
    db: AsyncSession = Depends(get_db),
):
    """
    Submit a correction, privacy report, or identity dispute.
    Target types: person, source, claim, connection.
    Reasons: incorrect_information, incorrect_identity_match, outdated_information, privacy_concern, copyright_concern, wrong_source.
    """
    user_id = user.get("sub") if user else None
    report = Report(
        user_id=user_id,
        target_type=req.target_type,
        target_id=req.target_id,
        reason=req.reason,
        description=req.description,
        status="open",
    )
    db.add(report)
    await db.commit()
    await db.refresh(report)
    return APIResponse(data=ReportRead.model_validate(report))


@router.get("", response_model=APIResponse[List[ReportRead]])
async def list_user_reports(
    user: Dict[str, Any] = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """List reports submitted by authenticated user."""
    user_id = user.get("sub", "")
    stmt = select(Report).where(Report.user_id == user_id).order_by(Report.created_at.desc())
    res = await db.execute(stmt)
    reports = res.scalars().all()
    return APIResponse(data=[ReportRead.model_validate(r) for r in reports])
