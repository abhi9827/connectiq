"""Research Workspaces endpoints."""

from typing import Any, Dict, List
from fastapi import APIRouter, Depends, status
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.core.security import get_current_user
from app.models.research import ResearchProject
from app.repositories.research import ResearchRepository
from app.schemas.common import APIResponse
from app.schemas.research import WorkspaceCreate, ResearchProjectRead

router = APIRouter(prefix="/workspaces", tags=["Research Workspaces"])


@router.get("", response_model=APIResponse[List[ResearchProjectRead]])
async def list_workspaces(
    user: Dict[str, Any] = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Retrieve all research workspaces owned by the authenticated user."""
    repo = ResearchRepository(db)
    user_id = user.get("sub", "")
    projects = await repo.list_by_user(user_id)
    return APIResponse(data=[ResearchProjectRead.model_validate(p) for p in projects])


@router.post("", response_model=APIResponse[ResearchProjectRead], status_code=status.HTTP_201_CREATED)
async def create_workspace(
    req: WorkspaceCreate,
    user: Dict[str, Any] = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Create a new research workspace."""
    repo = ResearchRepository(db)
    user_id = user.get("sub", "")
    project = ResearchProject(
        user_id=user_id,
        name=req.name,
        description=req.description,
        query=req.query or req.name,
        status="queued",
        progress=0,
        current_step="Workspace created.",
    )
    created = await repo.create(project)
    await db.commit()
    await db.refresh(created)
    return APIResponse(data=ResearchProjectRead.model_validate(created))
