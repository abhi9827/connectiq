"""Evidence, Claim verification, and Conflict Detection Service."""

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.exceptions import EntityNotFoundException
from app.models.claim import Claim
from app.repositories.evidence import EvidenceRepository
from app.repositories.sources import SourceRepository
from app.utils.dates import calculate_freshness
from app.schemas.evidence import EvidenceRead, SourceRead, ClaimRead


class EvidenceService:
    def __init__(self, db: AsyncSession):
        self.db = db
        self.evidence_repo = EvidenceRepository(db)
        self.source_repo = SourceRepository(db)

    async def get_evidence(self, evidence_id: str) -> EvidenceRead:
        ev = await self.evidence_repo.get_evidence_by_id(evidence_id)
        if not ev:
            raise EntityNotFoundException("Evidence", evidence_id)
        return EvidenceRead.model_validate(ev)

    async def get_source(self, source_id: str) -> SourceRead:
        src = await self.source_repo.get_by_id(source_id)
        if not src:
            raise EntityNotFoundException("Source", source_id)
        src_read = SourceRead.model_validate(src)
        src_read.freshness = calculate_freshness(src.retrieved_at)
        return src_read

    async def get_claim(self, claim_id: str) -> ClaimRead:
        c = await self.evidence_repo.get_claim_by_id(claim_id)
        if not c:
            raise EntityNotFoundException("Claim", claim_id)
        return ClaimRead.model_validate(c)

    async def detect_and_update_conflicts(self, person_id: str, claim_type: str) -> None:
        """
        Check if multiple active claims of the same type exist with differing values.
        If they contradict, neutrally set status='conflicting' so frontend surfaces:
        'Conflicting public information'.
        """
        stmt = select(Claim).where(
            Claim.subject_person_id == person_id,
            Claim.claim_type == claim_type,
            Claim.status.in_(["supported", "conflicting"]),
        )
        res = await self.db.execute(stmt)
        claims = res.scalars().all()

        if len(claims) <= 1:
            return

        # Compare claim values
        first_val = claims[0].value_json
        has_divergence = False
        for c in claims[1:]:
            if c.value_json != first_val:
                has_divergence = True
                break

        if has_divergence:
            for c in claims:
                c.status = "conflicting"
            await self.db.flush()
