"""Admin Entity Resolution, Merge, and Split endpoints."""

from typing import Any, Dict, List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query, status
from pydantic import BaseModel, Field
from sqlalchemy import select, desc
from sqlalchemy.ext.asyncio import AsyncSession
from app.api.v1.admin.security import require_moderator
from app.core.database import get_db
from app.models.resolution import (
    EntityResolutionCandidate,
)
from app.schemas.common import APIResponse
from app.services.entity_merge_service import EntityMergeService

router = APIRouter(prefix="/entities", tags=["Admin - Entities"])


class MergeRequest(BaseModel):
    source_person_id: str = Field(..., description="ID of entity being absorbed")
    target_person_id: str = Field(..., description="ID of primary entity retaining identity")
    reason: str = Field(..., description="Auditable justification for merging records")
    confidence: float = Field(0.95, ge=0.0, le=1.0)


@router.get("/candidates", response_model=APIResponse[List[Dict[str, Any]]])
async def list_resolution_candidates(
    status: Optional[str] = None,
    limit: int = Query(50, ge=1, le=100),
    admin: Dict[str, Any] = Depends(require_moderator),
    db: AsyncSession = Depends(get_db),
):
    """List entity resolution candidates detected by cross-platform signals."""
    stmt = select(EntityResolutionCandidate).order_by(desc(EntityResolutionCandidate.confidence))
    if status:
        stmt = stmt.where(EntityResolutionCandidate.status == status)
    stmt = stmt.limit(limit)

    res = await db.execute(stmt)
    candidates = res.scalars().all()
    results = [
        {
            "id": c.id,
            "entity_type": c.entity_type,
            "entity_a_id": c.entity_a_id,
            "entity_b_id": c.entity_b_id,
            "confidence": c.confidence,
            "status": c.status,
            "signals": [
                {"signal_type": s.signal_type, "confidence": s.confidence, "metadata": s.metadata_json}
                for s in c.signals
            ],
            "created_at": c.created_at.isoformat(),
        }
        for c in candidates
    ]
    return APIResponse(data=results)


@router.post("/merge", response_model=APIResponse[Dict[str, Any]], status_code=status.HTTP_200_OK)
async def merge_entities(
    body: MergeRequest,
    admin: Dict[str, Any] = Depends(require_moderator),
    db: AsyncSession = Depends(get_db),
):
    """Safely merge Person A into Person B, preserving all original IDs, evidence, and audit logs."""
    try:
        merge_event = await EntityMergeService.merge_entities(
            db=db,
            source_person_id=body.source_person_id,
            target_person_id=body.target_person_id,
            reason=body.reason,
            confidence=body.confidence,
            performed_by=admin.get("sub"),
        )
        return APIResponse(
            data={
                "merge_event_id": merge_event.id,
                "source_person_id": merge_event.source_entity_id,
                "target_person_id": merge_event.target_entity_id,
                "status": "merged",
            }
        )
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))


@router.post("/split/{merge_event_id}", response_model=APIResponse[Dict[str, Any]])
async def split_entities(
    merge_event_id: str,
    admin: Dict[str, Any] = Depends(require_moderator),
    db: AsyncSession = Depends(get_db),
):
    """Reverse a previous entity merge event safely, restoring all associations without data loss."""
    try:
        success = await EntityMergeService.split_entities(
            db=db,
            merge_event_id=merge_event_id,
            performed_by=admin.get("sub"),
        )
        return APIResponse(
            data={"merge_event_id": merge_event_id, "split_successful": success}
        )
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
