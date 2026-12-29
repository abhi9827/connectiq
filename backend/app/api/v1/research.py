"""Research engine endpoints."""

from typing import Any, Dict, Optional
from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.core.rate_limit import rate_limit
from app.core.security import get_current_user_optional
from app.services.research_job_service import ResearchJobService
from app.services.research_service import ResearchService
from app.services.research_snapshot_service import ResearchSnapshotService
from app.schemas.common import APIResponse
from app.schemas.research import (
    ResearchRequest,
    ResearchProjectRead,
    ResearchStatusResponse,
)

router = APIRouter(prefix="/research", tags=["Research"])


@router.post(
    "",
    response_model=APIResponse[ResearchProjectRead],
    status_code=status.HTTP_202_ACCEPTED,
    dependencies=[Depends(rate_limit(max_requests=10, window_seconds=60))],
)
@router.post(
    "/person",
    response_model=APIResponse[ResearchProjectRead],
    status_code=status.HTTP_202_ACCEPTED,
    dependencies=[Depends(rate_limit(max_requests=10, window_seconds=60))],
)
async def start_research_job(
    req: ResearchRequest,
    user: Optional[Dict[str, Any]] = Depends(get_current_user_optional),
    db: AsyncSession = Depends(get_db),
):
    """Initiate an asynchronous multi-provider public research job."""
    user_id = user.get("sub") if user else None
    project = await ResearchJobService.create_and_enqueue_job(db, req, user_id=user_id)
    return APIResponse(data=ResearchProjectRead.model_validate(project))


@router.post("/{project_id}/cancel", response_model=APIResponse[Dict[str, Any]])
async def cancel_research_job(
    project_id: str,
    user: Optional[Dict[str, Any]] = Depends(get_current_user_optional),
    db: AsyncSession = Depends(get_db),
):
    """Cancel an ongoing background research job."""
    user_id = user.get("sub") if user else None
    success = await ResearchJobService.cancel_job(db, project_id, user_id=user_id)
    return APIResponse(data={"id": project_id, "cancelled": success, "message": "Research job cancelled."})


@router.get("/{project_id}/diff", response_model=APIResponse[Dict[str, Any]])
async def get_research_diff(
    project_id: str,
    current_snapshot_id: str = Query(..., description="ID of the current snapshot"),
    previous_snapshot_id: str = Query(..., description="ID of the previous snapshot"),
    db: AsyncSession = Depends(get_db),
):
    """Compare two research snapshot versions to detect what changed over time."""
    diff = await ResearchSnapshotService.compute_diff(
        db, current_snapshot_id, previous_snapshot_id
    )
    return APIResponse(data=diff)


@router.get("/{project_id}", response_model=APIResponse[ResearchProjectRead])
async def get_research_project(
    project_id: str,
    db: AsyncSession = Depends(get_db),
):
    """Retrieve research project dossier, linked people, and public sources."""
    service = ResearchService(db)
    project = await service.get_project(project_id)
    return APIResponse(data=ResearchProjectRead.model_validate(project))


@router.get("/{project_id}/status", response_model=APIResponse[ResearchStatusResponse])
async def get_research_status(
    project_id: str,
    db: AsyncSession = Depends(get_db),
):
    """Poll live progress (0..100) and current pipeline step."""
    service = ResearchService(db)
    status_resp = await service.get_status(project_id)
    return APIResponse(data=status_resp)


@router.delete("/{project_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_research_project(
    project_id: str,
    db: AsyncSession = Depends(get_db),
):
    """Delete a research project workspace."""
    service = ResearchService(db)
    project = await service.get_project(project_id)
    await service.repo.delete(project)
    await db.commit()
