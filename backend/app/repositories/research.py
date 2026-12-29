"""Research Projects and Workspaces Repository."""

from datetime import datetime, timezone
from typing import List, Optional
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.research import (
    ResearchProject,
    ResearchProjectPeople,
    ResearchProjectSources,
)


class ResearchRepository:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def create(self, project: ResearchProject) -> ResearchProject:
        self.db.add(project)
        await self.db.flush()
        return project

    async def get_by_id(self, project_id: str) -> Optional[ResearchProject]:
        stmt = select(ResearchProject).where(ResearchProject.id == project_id)
        result = await self.db.execute(stmt)
        return result.scalar_one_or_none()

    async def update_status(
        self,
        project_id: str,
        status: str,
        progress: int,
        current_step: str,
        error: Optional[str] = None,
    ) -> Optional[ResearchProject]:
        project = await self.get_by_id(project_id)
        if not project:
            return None

        project.status = status
        project.progress = progress
        project.current_step = current_step
        if error:
            project.error = error
        if status in ("completed", "failed"):
            project.completed_at = datetime.now(timezone.utc)

        await self.db.flush()
        return project

    async def link_person(self, project_id: str, person_id: str) -> None:
        stmt = select(ResearchProjectPeople).where(
            ResearchProjectPeople.research_project_id == project_id,
            ResearchProjectPeople.person_id == person_id,
        )
        existing = (await self.db.execute(stmt)).scalar_one_or_none()
        if not existing:
            link = ResearchProjectPeople(research_project_id=project_id, person_id=person_id)
            self.db.add(link)
            await self.db.flush()

    async def link_source(self, project_id: str, source_id: str) -> None:
        stmt = select(ResearchProjectSources).where(
            ResearchProjectSources.research_project_id == project_id,
            ResearchProjectSources.source_id == source_id,
        )
        existing = (await self.db.execute(stmt)).scalar_one_or_none()
        if not existing:
            link = ResearchProjectSources(research_project_id=project_id, source_id=source_id)
            self.db.add(link)
            await self.db.flush()

    async def list_by_user(self, user_id: str) -> List[ResearchProject]:
        stmt = (
            select(ResearchProject)
            .where(ResearchProject.user_id == user_id)
            .order_by(ResearchProject.created_at.desc())
        )
        result = await self.db.execute(stmt)
        return list(result.scalars().all())

    async def delete(self, project: ResearchProject) -> None:
        await self.db.delete(project)
        await self.db.flush()
