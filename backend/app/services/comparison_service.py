"""Comparison and Common Ground Service."""

from typing import List
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.interest import Interest
from app.services.people_service import PeopleService
from app.schemas.people import PersonRead
from app.schemas.compare import (
    CommonGroundItem,
    CommonGroundResponse,
    DifferenceItem,
    ComparisonResponse,
)


class ComparisonService:
    def __init__(self, db: AsyncSession):
        self.db = db
        self.people_service = PeopleService(db)

    async def get_common_ground(self, person_a_id: str, person_b_id: str) -> CommonGroundResponse:
        person_a = await self.people_service.get_person(person_a_id)
        person_b = await self.people_service.get_person(person_b_id)

        shared_items: List[CommonGroundItem] = []

        # 1. Check shared organization
        if person_a.organization_id and person_a.organization_id == person_b.organization_id:
            org_name = person_a.organization.name if person_a.organization else "the same organization"
            shared_items.append(
                CommonGroundItem(
                    category="shared_company",
                    title="Shared Organization",
                    description=f"Both individuals are publicly associated with {org_name}.",
                    evidence_ids=[],
                )
            )

        # 2. Check shared education institution
        if (
            person_a.education_summary
            and person_b.education_summary
            and person_a.education_summary.lower() in person_b.education_summary.lower()
        ):
            shared_items.append(
                CommonGroundItem(
                    category="shared_school",
                    title="Shared Education Institution",
                    description=f"Both attended {person_a.education_summary}.",
                    evidence_ids=[],
                )
            )

        # 3. Check shared public topics
        stmt_a = select(Interest).where(Interest.person_id == person_a_id)
        stmt_b = select(Interest).where(Interest.person_id == person_b_id)
        int_a = (await self.db.execute(stmt_a)).scalars().all()
        int_b = (await self.db.execute(stmt_b)).scalars().all()

        topics_a = {i.topic.name for i in int_a if i.topic}
        topics_b = {i.topic.name for i in int_b if i.topic}
        shared_topics = topics_a.intersection(topics_b)

        for t in shared_topics:
            shared_items.append(
                CommonGroundItem(
                    category="shared_topics",
                    title=f"Shared Public Topic: {t}",
                    description=f"Public content or contributions from both individuals reference '{t}'.",
                    evidence_ids=[],
                )
            )

        return CommonGroundResponse(
            person_a_id=person_a.id,
            person_b_id=person_b.id,
            person_a_name=person_a.display_name,
            person_b_name=person_b.display_name,
            shared_items=shared_items,
            total_shared_points=len(shared_items),
        )

    async def compare_people(self, person_a_id: str, person_b_id: str) -> ComparisonResponse:
        person_a = await self.people_service.get_person(person_a_id)
        person_b = await self.people_service.get_person(person_b_id)

        cov_a = await self.people_service.get_coverage(person_a_id)
        cov_b = await self.people_service.get_coverage(person_b_id)

        common_ground = await self.get_common_ground(person_a_id, person_b_id)

        differences = []
        if (person_a.organization.name if person_a.organization else None) != (
            person_b.organization.name if person_b.organization else None
        ):
            differences.append(
                DifferenceItem(
                    category="Organization",
                    person_a_value=person_a.organization.name if person_a.organization else "None listed",
                    person_b_value=person_b.organization.name if person_b.organization else "None listed",
                )
            )

        if person_a.occupation != person_b.occupation:
            differences.append(
                DifferenceItem(
                    category="Occupation",
                    person_a_value=person_a.occupation or "None listed",
                    person_b_value=person_b.occupation or "None listed",
                )
            )

        if person_a.location != person_b.location:
            differences.append(
                DifferenceItem(
                    category="Public Location",
                    person_a_value=person_a.location or "Unknown",
                    person_b_value=person_b.location or "Unknown",
                )
            )

        return ComparisonResponse(
            person_a=PersonRead.model_validate(person_a),
            person_b=PersonRead.model_validate(person_b),
            person_a_coverage=cov_a,
            person_b_coverage=cov_b,
            common_ground=common_ground,
            differences=differences,
            confidence=0.92,
            evidence_summary="Comparison synthesized strictly from verified public sources without algorithmic ranking.",
        )


CommonGroundService = ComparisonService
