"""Unit tests for EntityMergeService: safe merge and reverse split."""

import pytest
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.person import Person, ExternalAccount
from app.models.claim import Claim
from app.services.entity_merge_service import EntityMergeService


@pytest.mark.asyncio
async def test_merge_and_split_entities(db_session: AsyncSession):
    # 1. Create Person A and Person B
    person_a = Person(
        canonical_name="Alex Rivera",
        display_name="Alex Rivera",
        username="arivera",
        occupation="Software Engineer",
    )
    person_b = Person(
        canonical_name="Alexander Rivera",
        display_name="Alexander Rivera",
        username="alex_rivera",
        occupation="Lead Architect",
    )
    db_session.add_all([person_a, person_b])
    await db_session.commit()
    await db_session.refresh(person_a)
    await db_session.refresh(person_b)

    # Add account and claim to Person A
    acc = ExternalAccount(
        person_id=person_a.id,
        provider="github",
        username="arivera",
        profile_url="https://github.com/arivera",
    )
    claim = Claim(
        subject_person_id=person_a.id,
        claim_type="works_as",
        claim_text="Works as Software Engineer",
    )
    db_session.add_all([acc, claim])
    await db_session.commit()
    await db_session.refresh(acc)
    await db_session.refresh(claim)

    # 2. Merge Person A into Person B
    merge_event = await EntityMergeService.merge_entities(
        db=db_session,
        source_person_id=person_a.id,
        target_person_id=person_b.id,
        reason="Same person confirmed via matching GitHub repository and public website.",
        confidence=0.98,
        performed_by="admin-user-01",
    )

    assert merge_event.id is not None
    assert merge_event.source_entity_id == person_a.id
    assert merge_event.target_entity_id == person_b.id
    assert person_a.is_merged is True
    assert person_a.merged_into_id == person_b.id

    # Refresh claim & account: they should now point to Person B
    await db_session.refresh(acc)
    await db_session.refresh(claim)
    assert acc.person_id == person_b.id
    assert claim.subject_person_id == person_b.id

    # 3. Split: Reverse the merge operation
    split_success = await EntityMergeService.split_entities(
        db=db_session,
        merge_event_id=merge_event.id,
        performed_by="admin-user-01",
    )
    assert split_success is True

    # Re-verify: Person A is unmerged, account and claim point back to Person A
    await db_session.refresh(person_a)
    await db_session.refresh(acc)
    await db_session.refresh(claim)
    assert person_a.is_merged is False
    assert person_a.merged_into_id is None
    assert acc.person_id == person_a.id
    assert claim.subject_person_id == person_a.id
