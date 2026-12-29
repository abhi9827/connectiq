"""Integration tests for Universal Search API endpoint."""

import pytest
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.person import Person
from app.models.organization import Organization
from app.models.topic import Topic


@pytest.mark.asyncio
async def test_universal_search_multi_domain(client: AsyncClient, db_session: AsyncSession):
    # Setup test entities
    person = Person(canonical_name="Maya Sharma", display_name="Maya Sharma", occupation="Mobile Engineer")
    org = Organization(name="Nova Labs", domain="novalabs.com")
    topic = Topic(name="Flutter Framework", slug="flutter-framework")

    db_session.add_all([person, org, topic])
    await db_session.commit()

    # Search for "Maya"
    resp = await client.get("/api/v1/search?q=Maya")
    assert resp.status_code == 200
    res_data = resp.json()["data"]
    assert res_data["total_results"] >= 1
    types = [item["type"] for item in res_data["results"]]
    assert "person" in types

    # Search for "Nova"
    resp_org = await client.get("/api/v1/search?q=Nova")
    assert resp_org.status_code == 200
    res_org_data = resp_org.json()["data"]
    org_types = [item["type"] for item in res_org_data["results"]]
    assert "organization" in org_types
