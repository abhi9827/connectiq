"""Unit tests for ResearchSnapshotService: snapshotting and differential analysis."""

import pytest
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.person import Person
from app.models.claim import Claim
from app.models.research import ResearchProject
from app.services.research_snapshot_service import ResearchSnapshotService


@pytest.mark.asyncio
async def test_snapshot_creation_and_diff(db_session: AsyncSession):
    # Create Person and Project
    person = Person(
        canonical_name="Maya Lin",
        display_name="Maya Lin",
        occupation="Data Scientist",
    )
    proj = ResearchProject(
        query="Maya Lin",
        status="completed",
        progress=100,
        current_step="Completed",
    )
    db_session.add_all([person, proj])
    await db_session.commit()
    await db_session.refresh(person)
    await db_session.refresh(proj)

    # Claim 1
    c1 = Claim(
        subject_person_id=person.id,
        claim_type="works_at",
        claim_text="Works at Nova Labs",
        status="supported",
    )
    db_session.add(c1)
    await db_session.commit()

    # Snapshot 1
    snap_1 = await ResearchSnapshotService.create_snapshot(
        db_session, research_project_id=proj.id, person_id=person.id
    )
    assert snap_1.claim_count == 1

    # Add Claim 2
    c2 = Claim(
        subject_person_id=person.id,
        claim_type="published",
        claim_text="Published paper on distributed systems",
        status="supported",
    )
    db_session.add(c2)
    await db_session.commit()

    # Snapshot 2
    snap_2 = await ResearchSnapshotService.create_snapshot(
        db_session, research_project_id=proj.id, person_id=person.id
    )
    assert snap_2.claim_count == 2

    # Compute diff
    diff = await ResearchSnapshotService.compute_diff(
        db_session,
        current_snapshot_id=snap_2.id,
        previous_snapshot_id=snap_1.id,
    )
    assert len(diff["new_claims"]) == 1
    assert diff["new_claims"][0]["text"] == "Published paper on distributed systems"
    assert len(diff["removed_claims"]) == 0
