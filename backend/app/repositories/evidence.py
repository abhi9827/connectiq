"""Evidence and Claims Repository."""

from typing import List, Optional
from sqlalchemy import select, and_
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.evidence import Evidence
from app.models.claim import Claim, ClaimEvidence


class EvidenceRepository:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def create_evidence(self, evidence: Evidence) -> Evidence:
        self.db.add(evidence)
        await self.db.flush()
        return evidence

    async def get_evidence_by_id(self, evidence_id: str) -> Optional[Evidence]:
        stmt = select(Evidence).where(Evidence.id == evidence_id)
        result = await self.db.execute(stmt)
        return result.scalar_one_or_none()

    async def list_evidence_by_source(self, source_id: str) -> List[Evidence]:
        stmt = select(Evidence).where(Evidence.source_id == source_id)
        result = await self.db.execute(stmt)
        return list(result.scalars().all())

    # Claims
    async def create_claim(self, claim: Claim) -> Claim:
        self.db.add(claim)
        await self.db.flush()
        return claim

    async def get_claim_by_id(self, claim_id: str) -> Optional[Claim]:
        stmt = select(Claim).where(Claim.id == claim_id)
        result = await self.db.execute(stmt)
        return result.scalar_one_or_none()

    async def list_claims_for_person(self, person_id: str) -> List[Claim]:
        stmt = select(Claim).where(Claim.subject_person_id == person_id)
        result = await self.db.execute(stmt)
        return list(result.scalars().all())

    async def link_claim_evidence(self, claim_id: str, evidence_id: str) -> None:
        stmt = select(ClaimEvidence).where(
            ClaimEvidence.claim_id == claim_id,
            ClaimEvidence.evidence_id == evidence_id,
        )
        existing = (await self.db.execute(stmt)).scalar_one_or_none()
        if not existing:
            link = ClaimEvidence(claim_id=claim_id, evidence_id=evidence_id)
            self.db.add(link)
            await self.db.flush()

    async def find_conflicting_claims(self, person_id: str, claim_type: str) -> List[Claim]:
        """Find active claims of the same type for a person where status is conflicting."""
        stmt = select(Claim).where(
            and_(
                Claim.subject_person_id == person_id,
                Claim.claim_type == claim_type,
                Claim.status == "conflicting",
            )
        )
        result = await self.db.execute(stmt)
        return list(result.scalars().all())
