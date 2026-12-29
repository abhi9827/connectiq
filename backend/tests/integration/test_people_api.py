"""Integration tests for People API endpoints."""

import pytest
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.person import Person, ExternalAccount
from app.models.claim import Claim


@pytest.mark.asyncio
async def test_get_people_list_and_detail(client: AsyncClient, db_session: AsyncSession):
    # Setup test person
    person = Person(
        canonical_name="Alex Morgan",
        display_name="Alex Morgan",
        username="alexmorgan",
        occupation="Systems Architect",
        bio="Distributed systems engineer.",
    )
    db_session.add(person)
    await db_session.flush()

    acc = ExternalAccount(
        person_id=person.id,
        provider="github",
        username="alexmorgan",
        profile_url="https://github.com/alexmorgan",
    )
    db_session.add(acc)

    claim = Claim(
        subject_person_id=person.id,
        claim_type="works_at",
        claim_text="Works as Systems Architect",
        confidence=0.95,
    )
    db_session.add(claim)
    await db_session.commit()

    # 1. List people
    resp = await client.get("/api/v1/people")
    assert resp.status_code == 200
    data = resp.json()
    assert "items" in data
    assert len(data["items"]) >= 1

    # 2. Get person profile detail
    resp_detail = await client.get(f"/api/v1/people/{person.id}")
    assert resp_detail.status_code == 200
    d_json = resp_detail.json()
    assert d_json["data"]["canonical_name"] == "Alex Morgan"
    assert len(d_json["data"]["external_accounts"]) == 1

    # 3. Get person coverage
    resp_cov = await client.get(f"/api/v1/people/{person.id}/coverage")
    assert resp_cov.status_code == 200
    c_json = resp_cov.json()
    assert c_json["data"]["profiles"] == 1
    assert c_json["data"]["claims"] >= 1

    # 4. Get person explanation
    resp_exp = await client.get(f"/api/v1/people/{person.id}/explanation")
    assert resp_exp.status_code == 200
    exp_json = resp_exp.json()
    assert len(exp_json["data"]["reasons"]) >= 1
