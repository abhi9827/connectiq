"""AI Service: Orchestrates evidence retrieval and grounded inference."""

from typing import List
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.ai import get_ai_provider
from app.core.exceptions import EntityNotFoundException
from app.models.person import Person
from app.models.claim import Claim
from app.repositories.evidence import EvidenceRepository
from app.schemas.ai import (
    AskRequest,
    AskResponse,
    ExplainRequest,
    ExplainResponse,
    SummarizeRequest,
    SummarizeResponse,
)
from app.schemas.evidence import EvidenceRead, SourceRead


class AIService:
    def __init__(self, db: AsyncSession):
        self.db = db
        self.ai = get_ai_provider()
        self.evidence_repo = EvidenceRepository(db)

    async def ask_linklens(self, req: AskRequest) -> AskResponse:
        p_stmt = select(Person).where(Person.id == req.person_id)
        p_res = await self.db.execute(p_stmt)
        person = p_res.scalar_one_or_none()
        if not person:
            raise EntityNotFoundException("Person", req.person_id)

        # Retrieve all verified claims for this person
        claims_stmt = select(Claim).where(Claim.subject_person_id == req.person_id)
        claims = (await self.db.execute(claims_stmt)).scalars().all()

        # Retrieve evidence items
        evidence_items = []
        for c in claims:
            if hasattr(c, "evidence_items"):
                evidence_items.extend(c.evidence_items)

        claims_data = [
            {"id": c.id, "claim_text": c.claim_text, "claim_type": c.claim_type, "confidence": c.confidence}
            for c in claims
        ]
        evidence_data = [
            {"id": ev.id, "source_id": ev.source_id, "excerpt": ev.excerpt, "confidence": ev.confidence}
            for ev in evidence_items
        ]

        ai_res = await self.ai.answer_question(
            question=req.question,
            person_name=person.canonical_name,
            claims=claims_data,
            evidence=evidence_data,
        )

        return AskResponse(
            answer=ai_res.text,
            evidence_ids=ai_res.evidence_ids,
            source_ids=ai_res.source_ids,
            confidence=ai_res.confidence,
            limitations=ai_res.limitations,
        )

    async def explain_claim(self, req: ExplainRequest) -> ExplainResponse:
        claim = await self.evidence_repo.get_claim_by_id(req.claim_id)
        if not claim:
            raise EntityNotFoundException("Claim", req.claim_id)

        supporting_evidence = claim.evidence_items if hasattr(claim, "evidence_items") else []

        # Find any conflicting claims of same type
        conflicting_claims = await self.evidence_repo.find_conflicting_claims(
            claim.subject_person_id, claim.claim_type
        )
        conflicting_evidence = []
        for cc in conflicting_claims:
            if cc.id != claim.id and hasattr(cc, "evidence_items"):
                conflicting_evidence.extend(cc.evidence_items)

        claim_dict = {
            "id": claim.id,
            "claim_text": claim.claim_text,
            "claim_type": claim.claim_type,
            "confidence": claim.confidence,
            "status": claim.status,
        }
        sup_data = [{"id": ev.id, "source_id": ev.source_id, "excerpt": ev.excerpt} for ev in supporting_evidence]
        conf_data = [{"id": ev.id, "source_id": ev.source_id, "excerpt": ev.excerpt} for ev in conflicting_evidence]

        ai_res = await self.ai.explain_claim(claim_dict, sup_data, conf_data)

        # Collect source models
        sources: List[SourceRead] = []
        for ev in supporting_evidence:
            if hasattr(ev, "source") and ev.source:
                sources.append(SourceRead.model_validate(ev.source))

        return ExplainResponse(
            claim_id=claim.id,
            claim_text=claim.claim_text,
            explanation=ai_res.text,
            confidence=claim.confidence,
            supporting_evidence=[EvidenceRead.model_validate(ev) for ev in supporting_evidence],
            sources=sources,
            conflicting_evidence=[EvidenceRead.model_validate(ev) for ev in conflicting_evidence],
            limitations=ai_res.limitations,
        )

    async def summarize_person(self, req: SummarizeRequest) -> SummarizeResponse:
        p_stmt = select(Person).where(Person.id == req.person_id)
        p_res = await self.db.execute(p_stmt)
        person = p_res.scalar_one_or_none()
        if not person:
            raise EntityNotFoundException("Person", req.person_id)

        claims_stmt = select(Claim).where(Claim.subject_person_id == req.person_id)
        claims = (await self.db.execute(claims_stmt)).scalars().all()

        evidence_items = []
        for c in claims:
            if hasattr(c, "evidence_items"):
                evidence_items.extend(c.evidence_items)

        claims_data = [{"id": c.id, "claim_text": c.claim_text} for c in claims]
        evidence_data = [{"id": ev.id, "source_id": ev.source_id, "excerpt": ev.excerpt} for ev in evidence_items]

        ai_res = await self.ai.summarize_person(person.canonical_name, claims_data, evidence_data)

        return SummarizeResponse(
            person_id=person.id,
            canonical_name=person.canonical_name,
            summary=ai_res.text,
            key_public_facts=[c.claim_text for c in claims[:5]],
            evidence_ids=ai_res.evidence_ids,
            source_ids=ai_res.source_ids,
            confidence=ai_res.confidence,
            limitations=ai_res.limitations,
        )
