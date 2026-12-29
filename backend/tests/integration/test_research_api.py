import asyncio
import pytest
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession


@pytest.mark.asyncio
async def test_start_and_poll_research_job(client: AsyncClient, db_session: AsyncSession):
    # Start research in mock mode
    payload = {
        "query": "alexmorgan",
        "providers": ["github", "youtube", "web"],
    }
    resp = await client.post("/api/v1/research/person", json=payload)
    assert resp.status_code == 202
    data = resp.json()["data"]
    project_id = data["id"]
    assert data["status"] in ("queued", "completed")

    # Poll status until background task completes
    st_data = None
    for _ in range(30):
        resp_status = await client.get(f"/api/v1/research/{project_id}/status")
        assert resp_status.status_code == 200
        st_data = resp_status.json()["data"]
        if st_data["status"] == "completed":
            break
        await asyncio.sleep(0.05)

    assert st_data is not None
    assert st_data["id"] == project_id
    assert st_data["progress"] == 100
    assert st_data["status"] == "completed"


@pytest.mark.asyncio
async def test_cancel_research_job(client: AsyncClient, db_session: AsyncSession):
    payload = {
        "query": "cancellation-test",
        "providers": ["web"],
    }
    resp = await client.post("/api/v1/research", json=payload)
    assert resp.status_code == 202
    project_id = resp.json()["data"]["id"]

    # Cancel job
    cancel_resp = await client.post(f"/api/v1/research/{project_id}/cancel")
    assert cancel_resp.status_code == 200
    assert cancel_resp.json()["data"]["cancelled"] is True
