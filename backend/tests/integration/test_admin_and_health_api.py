"""Integration tests for Health, Feature Flags, and Admin endpoints."""

import pytest
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.user import User


@pytest.mark.asyncio
async def test_health_endpoints(client: AsyncClient, db_session: AsyncSession):
    # Root health
    resp = await client.get("/health")
    assert resp.status_code == 200
    assert resp.json()["status"] in ("healthy", "degraded")
    assert "database" in resp.json()

    # API v1 health
    resp_v1 = await client.get("/api/v1/health")
    assert resp_v1.status_code == 200
    data = resp_v1.json()["data"]
    assert data["status"] in ("healthy", "degraded")
    assert data["database"] == "healthy"

    # Provider health
    resp_prov = await client.get("/api/v1/health/providers")
    assert resp_prov.status_code == 200
    prov_data = resp_prov.json()["data"]
    assert "github" in prov_data
    assert "youtube" in prov_data


@pytest.mark.asyncio
async def test_feature_flags_endpoint(client: AsyncClient, db_session: AsyncSession):
    resp = await client.get("/api/v1/flags")
    assert resp.status_code == 200
    flags = resp.json()["data"]
    assert "youtube_research" in flags
    assert flags["youtube_research"] is True


@pytest.mark.asyncio
async def test_privacy_request_submission(client: AsyncClient, db_session: AsyncSession):
    body = {
        "request_type": "correction",
        "target_type": "person",
        "target_id": "person-12345",
        "description": "Please update my organization name.",
    }
    resp = await client.post("/api/v1/privacy/requests", json=body)
    assert resp.status_code == 202
    data = resp.json()["data"]
    assert data["status"] == "pending_review"
    assert "ticket_id" in data


@pytest.mark.asyncio
async def test_admin_system_stats(client: AsyncClient, db_session: AsyncSession):
    # Create admin user
    admin_user = User(
        email="admin@linklens.app",
        display_name="Admin User",
        role="admin",
    )
    db_session.add(admin_user)
    await db_session.commit()
    await db_session.refresh(admin_user)

    # In dev mode, mock bearer with admin user id
    headers = {"Authorization": f"Bearer mock-user-{admin_user.id}"}

    resp = await client.get("/api/v1/admin/system/stats", headers=headers)
    assert resp.status_code == 200
    stats = resp.json()["data"]
    assert "people" in stats
    assert "sources" in stats
