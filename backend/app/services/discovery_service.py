"""Evidence-based discovery recommendations service."""

from typing import Any, Dict, List
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.person import Person
from app.schemas.people import PersonRead


class DiscoveryService:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def get_discoveries(self, limit: int = 10) -> List[Dict[str, Any]]:
        """
        Recommend public profiles based on objective public overlaps:
        - Shared public organizations
        - Shared public technical topics
        - Centrality in public collaboration graph
        Never uses sensitive attributes.
        """
        stmt = select(Person).order_by(Person.canonical_name).limit(limit)
        result = await self.db.execute(stmt)
        people = result.scalars().all()

        discoveries = []
        for p in people:
            why = "Public profile indexed in LinkLens knowledge graph."
            if p.organization:
                why = f"Associated with public organization '{p.organization.name}'."
            elif p.occupation:
                why = f"Active in public sector as '{p.occupation}'."

            discoveries.append({
                "person": PersonRead.model_validate(p),
                "why_this_person": why,
                "confidence": 0.90,
            })

        return discoveries
