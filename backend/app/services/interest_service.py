"""Interest and Interest Evolution calculation service."""

from datetime import datetime, timezone
from typing import List
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.interest import Interest
from app.schemas.interests import InterestRead, InterestEvolution


class InterestService:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def get_interests(self, person_id: str) -> List[InterestRead]:
        stmt = select(Interest).where(Interest.person_id == person_id)
        result = await self.db.execute(stmt)
        interests = result.scalars().all()
        return [InterestRead.model_validate(i) for i in interests]

    async def get_evolution(self, person_id: str) -> List[InterestEvolution]:
        """
        Assess temporal evolution of public topics:
        - emerging: first observed recently (<90 days) with active frequency
        - stable: consistently observed over a long duration
        - declining: no mentions observed in last 180 days
        """
        stmt = select(Interest).where(Interest.person_id == person_id)
        result = await self.db.execute(stmt)
        interests = result.scalars().all()

        now = datetime.now(timezone.utc)
        evolution_list = []

        for i in interests:
            topic_name = i.topic.name if i.topic else "General"
            category = i.topic.category if i.topic else None

            fs = i.first_seen if i.first_seen.tzinfo else i.first_seen.replace(tzinfo=timezone.utc)
            ls = i.last_seen if i.last_seen.tzinfo else i.last_seen.replace(tzinfo=timezone.utc)

            age_days = (now - fs).days
            recency_days = (now - ls).days

            # Determine frequency and trend
            if recency_days > 180:
                trend = "declining"
                desc = f"'{topic_name}' has not been observed in public content during the past 6 months."
            elif age_days < 90:
                trend = "emerging"
                desc = f"'{topic_name}' has recently appeared across public activity."
            else:
                trend = "stable"
                desc = f"'{topic_name}' consistently recurs across public technical publications and contributions."

            evolution_list.append(
                InterestEvolution(
                    topic=topic_name,
                    category=category,
                    first_seen=fs,
                    last_seen=ls,
                    frequency=len(i.evidence_items) if hasattr(i, "evidence_items") else 1,
                    recent_frequency=1 if recency_days < 60 else 0,
                    trend=trend,
                    description=desc,
                )
            )

        return evolution_list
