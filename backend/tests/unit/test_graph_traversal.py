"""Unit tests for Graph traversal and multi-hop BFS pathfinding."""

import pytest
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.person import Person
from app.models.connection import Connection
from app.repositories.connections import PostgresGraphRepository


@pytest.mark.asyncio
async def test_subgraph_traversal_and_paths(db_session: AsyncSession):
    repo = PostgresGraphRepository(db_session)

    # Create 3 people: A, B, C
    p_a = Person(canonical_name="Person A", display_name="Person A", username="person_a")
    p_b = Person(canonical_name="Person B", display_name="Person B", username="person_b")
    p_c = Person(canonical_name="Person C", display_name="Person C", username="person_c")

    db_session.add_all([p_a, p_b, p_c])
    await db_session.flush()

    # Connection A -> B (1-hop)
    c1 = Connection(
        from_person_id=p_a.id,
        to_person_id=p_b.id,
        connection_type="works_at_same_company",
        strength=0.95,
        confidence=0.90,
    )
    # Connection B -> C (2-hop from A)
    c2 = Connection(
        from_person_id=p_b.id,
        to_person_id=p_c.id,
        connection_type="studied_at_same_institution",
        strength=0.90,
        confidence=0.88,
    )
    db_session.add_all([c1, c2])
    await db_session.commit()

    # 1. Test 1-hop subgraph from A: should contain A and B
    sub_1hop = await repo.traverse_subgraph(p_a.id, max_hops=1)
    node_ids_1 = [n["id"] for n in sub_1hop["nodes"]]
    assert p_a.id in node_ids_1
    assert p_b.id in node_ids_1
    assert p_c.id not in node_ids_1

    # 2. Test 2-hop subgraph from A: should contain A, B, and C
    sub_2hop = await repo.traverse_subgraph(p_a.id, max_hops=2)
    node_ids_2 = [n["id"] for n in sub_2hop["nodes"]]
    assert p_a.id in node_ids_2
    assert p_b.id in node_ids_2
    assert p_c.id in node_ids_2

    # 3. Test pathfinding A -> C (2 hops: A -> B -> C)
    paths = await repo.find_paths(p_a.id, p_c.id, max_hops=3)
    assert len(paths) == 1
    assert paths[0]["path"] == [p_a.id, p_b.id, p_c.id]
    assert paths[0]["path_length"] == 2
    assert paths[0]["relationship_types"] == ["works_at_same_company", "studied_at_same_institution"]
