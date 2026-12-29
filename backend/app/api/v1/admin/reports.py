"""Admin Reports and Moderation endpoints."""

from datetime import datetime, timezone
from typing import Any, Dict, List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query
from pydantic import BaseModel, Field
from sqlalchemy import select, desc
from sqlalchemy.ext.asyncio import AsyncSession
from app.api.v1.admin.security import require_moderator
from app.core.database import get_db
from app.models.saved import Report
from app.schemas.common import APIResponse

router = APIRouter(prefix="/reports", tags=["Admin - Reports"])


class ReportResolutionRequest(BaseModel):
    status: str = Field(..., description="resolved, rejected, reviewing")
    admin_notes: Optional[str] = None


@router.get("", response_model=APIResponse[List[Dict[str, Any]]])
async def list_reports(
    status: Optional[str] = None,
    limit: int = Query(50, ge=1, le=100),
    admin: Dict[str, Any] = Depends(require_moderator),
    db: AsyncSession = Depends(get_db),
):
    """List submitted user reports for incorrect data or privacy concerns."""
    stmt = select(Report).order_by(desc(Report.created_at))
    if status:
        stmt = stmt.where(Report.status == status)
    stmt = stmt.limit(limit)

    res = await db.execute(stmt)
    reports = res.scalars().all()
    results = [
        {
            "id": r.id,
            "user_id": r.user_id,
            "target_type": r.target_type,
            "target_id": r.target_id,
            "reason": r.reason,
            "description": r.description,
            "status": r.status,
            "admin_notes": r.admin_notes,
            "resolved_by": r.resolved_by,
            "resolved_at": r.resolved_at.isoformat() if r.resolved_at else None,
            "created_at": r.created_at.isoformat(),
        }
        for r in reports
    ]
    return APIResponse(data=results)


@router.patch("/{report_id}", response_model=APIResponse[Dict[str, Any]])
async def resolve_report(
    report_id: str,
    body: ReportResolutionRequest,
    admin: Dict[str, Any] = Depends(require_moderator),
    db: AsyncSession = Depends(get_db),
):
    """Update report review status and attach administrative notes."""
    res = await db.execute(select(Report).where(Report.id == report_id))
    report = res.scalars().first()
    if not report:
        raise HTTPException(status_code=404, detail="Report not found.")

    report.status = body.status
    report.admin_notes = body.admin_notes
    report.resolved_by = admin.get("sub")
    report.resolved_at = datetime.now(timezone.utc)
    await db.commit()

    return APIResponse(
        data={
            "id": report.id,
            "status": report.status,
            "admin_notes": report.admin_notes,
            "resolved_at": report.resolved_at.isoformat(),
        }
    )
