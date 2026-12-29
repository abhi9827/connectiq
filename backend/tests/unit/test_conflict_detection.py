"""Unit tests for Conflict Detection Service."""

import pytest
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.person import Person
from app.models.claim import Claim
from app.services.evidence_service import EvidenceService


@pytest.mark.asyncio
async def test_conflict_detection_divergent_claims(db_session: AsyncSession):
    service = EvidenceService(db_session)

    person = Person(canonical_name="Alex Test", display_name="Alex Test")
    db_session.add(person)
    await db_session.flush()

    # Claim 1: Works at Nova Labs
    claim1 = Claim(
        subject_person_id=person.id,
        claim_type="works_at",
        claim_text="Works at Nova Labs",
        value_json={"company": "Nova Labs"},
        status="supported",
    )
    # Claim 2: Works at Orbit Systems (Conflict!)
    claim2 = Claim(
        subject_person_id=person.id,
        claim_type="works_at",
        claim_text="Works at Orbit Systems",
        value_json={"company": "Orbit Systems"},
        status="supported",
    )
    db_session.add_all([claim1, claim2])
    await db_session.commit()

    # Run conflict detection
    await service.detect_and_update_conflicts(person.id, "works_at")
    await db_session.refresh(claim1)
    await db_session.refresh(claim2)

    assert claim1.status == "conflicting"
    assert claim2.status == "conflicting"
