"""Timeline Service for chronological public events."""

from datetime import datetime
from typing import List, Optional
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.timeline import TimelineEvent
from app.schemas.timeline import TimelineEventRead


class TimelineService:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def get_timeline(
        self,
        person_id: str,
        order: str = "desc",
        from_date: Optional[datetime] = None,
        to_date: Optional[datetime] = None,
    ) -> List[TimelineEventRead]:
        stmt = select(TimelineEvent).where(TimelineEvent.person_id == person_id)

        if from_date:
            stmt = stmt.where(TimelineEvent.occurred_at >= from_date)
        if to_date:
            stmt = stmt.where(TimelineEvent.occurred_at <= to_date)

        if order.lower() == "asc":
            stmt = stmt.order_by(TimelineEvent.occurred_at.asc())
        else:
            stmt = stmt.order_by(TimelineEvent.occurred_at.desc())

        result = await self.db.execute(stmt)
        events = result.scalars().all()
        return [TimelineEventRead.model_validate(e) for e in events]
