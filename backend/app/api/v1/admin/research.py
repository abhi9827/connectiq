"""Admin Research Management endpoints."""

from typing import Any, Dict, List
from fastapi import APIRouter, Depends, Query
from sqlalchemy import select, desc
from sqlalchemy.ext.asyncio import AsyncSession
from app.api.v1.admin.security import require_moderator
from app.core.database import get_db
from app.models.research import ResearchProject
from app.schemas.common import APIResponse
from app.services.research_job_service import ResearchJobService

router = APIRouter(prefix="/research", tags=["Admin - Research"])


@router.get("", response_model=APIResponse[List[Dict[str, Any]]])
async def list_all_research_jobs(
    status: str | None = None,
    limit: int = Query(50, ge=1, le=100),
    admin: Dict[str, Any] = Depends(require_moderator),
    db: AsyncSession = Depends(get_db),
):
    """Inspect all system research jobs."""
    stmt = select(ResearchProject).order_by(desc(ResearchProject.started_at))
    if status:
        stmt = stmt.where(ResearchProject.status == status)
    stmt = stmt.limit(limit)

    res = await db.execute(stmt)
    projects = res.scalars().all()
    results = [
        {
            "id": p.id,
            "user_id": p.user_id,
            "query": p.query,
            "status": p.status,
            "progress": p.progress,
            "current_step": p.current_step,
            "started_at": p.started_at.isoformat(),
            "completed_at": p.completed_at.isoformat() if p.completed_at else None,
            "error": p.error,
        }
        for p in projects
    ]
    return APIResponse(data=results)


@router.post("/{project_id}/cancel", response_model=APIResponse[Dict[str, Any]])
async def cancel_job_as_admin(
    project_id: str,
    admin: Dict[str, Any] = Depends(require_moderator),
    db: AsyncSession = Depends(get_db),
):
    """Cancel a research job by administrative action."""
    success = await ResearchJobService.cancel_job(db, project_id, user_id=admin.get("sub"))
    return APIResponse(data={"id": project_id, "cancelled": success})
