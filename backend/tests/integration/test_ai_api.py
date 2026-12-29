"""Integration tests for AI and grounded verification endpoints."""

import pytest
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.person import Person
from app.models.source import Source
from app.models.evidence import Evidence
from app.models.claim import Claim, ClaimEvidence


@pytest.mark.asyncio
async def test_ai_ask_and_explain(client: AsyncClient, db_session: AsyncSession):
    # Setup person, source, evidence, claim
    person = Person(canonical_name="Taylor Kim", display_name="Taylor Kim")
    db_session.add(person)
    await db_session.flush()

    source = Source(
        provider="github",
        url="https://github.com/taylorkim",
        title="GitHub Profile of Taylor Kim",
    )
    db_session.add(source)
    await db_session.flush()

    evidence = Evidence(
        source_id=source.id,
        evidence_type="profile_field",
        excerpt="Staff Infrastructure Engineer at Nova Labs working on Linux kernel.",
        confidence=0.98,
    )
    db_session.add(evidence)
    await db_session.flush()

    claim = Claim(
        subject_person_id=person.id,
        claim_type="works_at",
        claim_text="Staff Infrastructure Engineer at Nova Labs",
        confidence=0.98,
    )
    db_session.add(claim)
    await db_session.flush()

    ce = ClaimEvidence(claim_id=claim.id, evidence_id=evidence.id)
    db_session.add(ce)
    await db_session.commit()

    # 1. Ask question about person
    ask_payload = {
        "person_id": person.id,
        "question": "What company does Taylor Kim work at?",
    }
    resp_ask = await client.post("/api/v1/ai/ask", json=ask_payload)
    assert resp_ask.status_code == 200
    ask_data = resp_ask.json()["data"]
    assert "Nova Labs" in ask_data["answer"] or "Taylor Kim" in ask_data["answer"]
    assert len(ask_data["evidence_ids"]) >= 1

    # 2. Explain claim
    exp_payload = {"claim_id": claim.id}
    resp_exp = await client.post("/api/v1/ai/explain", json=exp_payload)
    assert resp_exp.status_code == 200
    exp_data = resp_exp.json()["data"]
    assert exp_data["claim_id"] == claim.id
    assert len(exp_data["supporting_evidence"]) >= 1

    # 3. Summarize person
    sum_payload = {"person_id": person.id}
    resp_sum = await client.post("/api/v1/ai/summarize", json=sum_payload)
    assert resp_sum.status_code == 200
    sum_data = resp_sum.json()["data"]
    assert "Taylor Kim" in sum_data["summary"]
