"""Unit tests for Common Ground comparison between people."""

import pytest
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.person import Person
from app.models.organization import Organization
from app.models.topic import Topic
from app.models.interest import Interest
from app.services.comparison_service import ComparisonService


@pytest.mark.asyncio
async def test_common_ground_calculation(db_session: AsyncSession):
    service = ComparisonService(db_session)

    # Organization
    org = Organization(name="Nova Labs")
    db_session.add(org)
    await db_session.flush()

    # Topic
    topic = Topic(name="Distributed Systems", slug="distributed-systems")
    db_session.add(topic)
    await db_session.flush()

    # Person A
    p_a = Person(
        canonical_name="Person A",
        display_name="Person A",
        organization_id=org.id,
        education_summary="Kathmandu Tech Institute",
    )
    # Person B
    p_b = Person(
        canonical_name="Person B",
        display_name="Person B",
        organization_id=org.id,
        education_summary="Kathmandu Tech Institute",
    )
    db_session.add_all([p_a, p_b])
    await db_session.flush()

    # Add shared interest
    i_a = Interest(person_id=p_a.id, topic_id=topic.id)
    i_b = Interest(person_id=p_b.id, topic_id=topic.id)
    db_session.add_all([i_a, i_b])
    await db_session.commit()

    res = await service.get_common_ground(p_a.id, p_b.id)
    categories = [item.category for item in res.shared_items]

    assert "shared_company" in categories
    assert "shared_school" in categories
    assert "shared_topics" in categories
    assert res.total_shared_points == 3
