"""Entity Merge and Split Service.

Implements safe, fully reversible entity merging and splitting with complete
provenance and association preservation.
"""

from datetime import datetime, timezone
import logging
from typing import Optional
from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.person import Person, ExternalAccount
from app.models.claim import Claim
from app.models.timeline import TimelineEvent
from app.models.connection import Connection
from app.models.content import Content
from app.models.media import Media
from app.models.resolution import EntityMergeEvent
from app.services.audit_service import AuditService

logger = logging.getLogger(__name__)


class EntityMergeService:
    @staticmethod
    async def merge_entities(
        db: AsyncSession,
        source_person_id: str,
        target_person_id: str,
        reason: str,
        confidence: float = 1.0,
        performed_by: Optional[str] = None,
    ) -> EntityMergeEvent:
        if source_person_id == target_person_id:
            raise ValueError("Cannot merge a person into themselves.")

        # 1. Fetch both people
        res_source = await db.execute(select(Person).where(Person.id == source_person_id))
        source_person = res_source.scalars().first()
        res_target = await db.execute(select(Person).where(Person.id == target_person_id))
        target_person = res_target.scalars().first()

        if not source_person or not target_person:
            raise ValueError("Both source and target people must exist.")

        # 2. Build snapshot of source associations before merge
        accounts_res = await db.execute(
            select(ExternalAccount.id).where(ExternalAccount.person_id == source_person_id)
        )
        claims_res = await db.execute(
            select(Claim.id).where(Claim.subject_person_id == source_person_id)
        )
        timeline_res = await db.execute(
            select(TimelineEvent.id).where(TimelineEvent.person_id == source_person_id)
        )
        content_res = await db.execute(
            select(Content.id).where(Content.author_person_id == source_person_id)
        )
        media_res = await db.execute(
            select(Media.id).where(Media.person_id == source_person_id)
        )
        conn_from_res = await db.execute(
            select(Connection.id).where(Connection.from_person_id == source_person_id)
        )
        conn_to_res = await db.execute(
            select(Connection.id).where(Connection.to_person_id == source_person_id)
        )

        snapshot_before = {
            "source_person_id": source_person_id,
            "target_person_id": target_person_id,
            "account_ids": [r[0] for r in accounts_res.all()],
            "claim_ids": [r[0] for r in claims_res.all()],
            "timeline_ids": [r[0] for r in timeline_res.all()],
            "content_ids": [r[0] for r in content_res.all()],
            "media_ids": [r[0] for r in media_res.all()],
            "conn_from_ids": [r[0] for r in conn_from_res.all()],
            "conn_to_ids": [r[0] for r in conn_to_res.all()],
        }

        # 3. Re-link source associations to target
        if snapshot_before["account_ids"]:
            await db.execute(
                update(ExternalAccount)
                .where(ExternalAccount.id.in_(snapshot_before["account_ids"]))
                .values(person_id=target_person_id)
            )
        if snapshot_before["claim_ids"]:
            await db.execute(
                update(Claim)
                .where(Claim.id.in_(snapshot_before["claim_ids"]))
                .values(subject_person_id=target_person_id)
            )
        if snapshot_before["timeline_ids"]:
            await db.execute(
                update(TimelineEvent)
                .where(TimelineEvent.id.in_(snapshot_before["timeline_ids"]))
                .values(person_id=target_person_id)
            )
        if snapshot_before["content_ids"]:
            await db.execute(
                update(Content)
                .where(Content.id.in_(snapshot_before["content_ids"]))
                .values(author_person_id=target_person_id)
            )
        if snapshot_before["media_ids"]:
            await db.execute(
                update(Media)
                .where(Media.id.in_(snapshot_before["media_ids"]))
                .values(person_id=target_person_id)
            )
        if snapshot_before["conn_from_ids"]:
            await db.execute(
                update(Connection)
                .where(Connection.id.in_(snapshot_before["conn_from_ids"]))
                .values(from_person_id=target_person_id)
            )
        if snapshot_before["conn_to_ids"]:
            await db.execute(
                update(Connection)
                .where(Connection.id.in_(snapshot_before["conn_to_ids"]))
                .values(to_person_id=target_person_id)
            )

        # 4. Mark source person as merged
        source_person.is_merged = True
        source_person.merged_into_id = target_person_id

        # 5. Record Merge Event
        merge_event = EntityMergeEvent(
            source_entity_id=source_person_id,
            target_entity_id=target_person_id,
            reason=reason,
            confidence=confidence,
            performed_by=performed_by,
            snapshot_before=snapshot_before,
        )
        db.add(merge_event)
        await db.commit()
        await db.refresh(merge_event)

        # Audit log
        await AuditService.log_action(
            db,
            action="ENTITY_MERGED",
            user_id=performed_by,
            resource_type="person",
            resource_id=target_person_id,
            metadata={"source_id": source_person_id, "merge_event_id": merge_event.id},
        )

        return merge_event

    @staticmethod
    async def split_entities(
        db: AsyncSession,
        merge_event_id: str,
        performed_by: Optional[str] = None,
    ) -> bool:
        """Reverse a previous entity merge event safely using its pre-merge snapshot."""
        res = await db.execute(
            select(EntityMergeEvent).where(EntityMergeEvent.id == merge_event_id)
        )
        merge_event = res.scalars().first()
        if not merge_event:
            raise ValueError(f"Merge event {merge_event_id} not found.")

        if merge_event.is_reverted:
            raise ValueError("This merge event has already been reverted (split).")

        snapshot = merge_event.snapshot_before or {}
        source_person_id = merge_event.source_entity_id
        target_person_id = merge_event.target_entity_id

        # Restore associations back to source_person_id
        if snapshot.get("account_ids"):
            await db.execute(
                update(ExternalAccount)
                .where(ExternalAccount.id.in_(snapshot["account_ids"]))
                .values(person_id=source_person_id)
            )
        if snapshot.get("claim_ids"):
            await db.execute(
                update(Claim)
                .where(Claim.id.in_(snapshot["claim_ids"]))
                .values(subject_person_id=source_person_id)
            )
        if snapshot.get("timeline_ids"):
            await db.execute(
                update(TimelineEvent)
                .where(TimelineEvent.id.in_(snapshot["timeline_ids"]))
                .values(person_id=source_person_id)
            )
        if snapshot.get("content_ids"):
            await db.execute(
                update(Content)
                .where(Content.id.in_(snapshot["content_ids"]))
                .values(author_person_id=source_person_id)
            )
        if snapshot.get("media_ids"):
            await db.execute(
                update(Media)
                .where(Media.id.in_(snapshot["media_ids"]))
                .values(person_id=source_person_id)
            )
        if snapshot.get("conn_from_ids"):
            await db.execute(
                update(Connection)
                .where(Connection.id.in_(snapshot["conn_from_ids"]))
                .values(from_person_id=source_person_id)
            )
        if snapshot.get("conn_to_ids"):
            await db.execute(
                update(Connection)
                .where(Connection.id.in_(snapshot["conn_to_ids"]))
                .values(to_person_id=source_person_id)
            )

        # Unmerge source person
        res_source = await db.execute(select(Person).where(Person.id == source_person_id))
        source_person = res_source.scalars().first()
        if source_person:
            source_person.is_merged = False
            source_person.merged_into_id = None

        # Mark merge event as reverted
        merge_event.is_reverted = True
        merge_event.reverted_at = datetime.now(timezone.utc)
        await db.commit()

        # Audit log
        await AuditService.log_action(
            db,
            action="ENTITY_SPLIT",
            user_id=performed_by,
            resource_type="person",
            resource_id=source_person_id,
            metadata={"merge_event_id": merge_event_id, "target_person_id": target_person_id},
        )

        return True
