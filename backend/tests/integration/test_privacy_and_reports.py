"""Integration tests for Privacy principles, removal requests, and user reports."""

import pytest
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession


@pytest.mark.asyncio
async def test_privacy_and_reports(client: AsyncClient, db_session: AsyncSession):
    # 1. Privacy policy
    resp_priv = await client.get("/api/v1/privacy")
    assert resp_priv.status_code == 200
    priv_data = resp_priv.json()["data"]
    assert len(priv_data["principles"]) >= 4
    assert priv_data["opt_out_available"] is True

    # 2. Removal request
    rem_payload = {
        "target_type": "person",
        "target_identifier": "test-id-123",
        "reason": "Request removal of public record",
        "contact_email": "user@example.com",
    }
    resp_rem = await client.post("/api/v1/privacy/remove-request", json=rem_payload)
    assert resp_rem.status_code == 202
    assert resp_rem.json()["data"]["status"] == "pending_review"

    # 3. Submit correction report
    report_payload = {
        "target_type": "claim",
        "target_id": "00000000-0000-0000-0000-000000000001",
        "reason": "outdated_information",
        "description": "The title changed in 2026.",
    }
    resp_rep = await client.post("/api/v1/reports", json=report_payload)
    assert resp_rep.status_code == 201
    assert resp_rep.json()["data"]["reason"] == "outdated_information"
