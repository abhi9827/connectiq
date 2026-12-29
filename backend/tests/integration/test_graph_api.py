"""Integration tests for Graph endpoints."""

import pytest
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.person import Person
from app.models.connection import Connection


@pytest.mark.asyncio
async def test_graph_endpoints(client: AsyncClient, db_session: AsyncSession):
    p1 = Person(canonical_name="Jordan Lee", display_name="Jordan Lee")
    p2 = Person(canonical_name="Sam Carter", display_name="Sam Carter")
    db_session.add_all([p1, p2])
    await db_session.flush()

    conn = Connection(
        from_person_id=p1.id,
        to_person_id=p2.id,
        connection_type="public_collaboration",
        strength=0.9,
        confidence=0.88,
    )
    db_session.add(conn)
    await db_session.commit()

    # 1. Direct connections
    resp_conn = await client.get(f"/api/v1/people/{p1.id}/connections")
    assert resp_conn.status_code == 200
    assert len(resp_conn.json()["data"]) == 1

    # 2. Subgraph
    resp_graph = await client.get(f"/api/v1/people/{p1.id}/graph?hops=2")
    assert resp_graph.status_code == 200
    g_data = resp_graph.json()["data"]
    assert g_data["root_id"] == p1.id
    assert len(g_data["nodes"]) == 2

    # 3. Pathfinding
    resp_paths = await client.get(f"/api/v1/people/{p1.id}/paths/{p2.id}")
    assert resp_paths.status_code == 200
    paths = resp_paths.json()["data"]["paths"]
    assert len(paths) == 1
    assert paths[0]["path_length"] == 1
