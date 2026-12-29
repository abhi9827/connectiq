"""Source Versioning and Change Detection Service.

Tracks historical snapshots of source content and detects public information shifts over time.
"""

from datetime import datetime, timezone
from typing import Tuple
from sqlalchemy import select, desc
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.source import Source
from app.models.versioning import SourceVersion
from app.utils.hashing import compute_sha256
from app.core.events import event_bus, SourceChanged


class SourceVersionService:
    @staticmethod
    async def record_source_fetch(
        db: AsyncSession,
        source_id: str,
        content_text: str,
    ) -> Tuple[SourceVersion, bool]:
        """Record a fetch for a source, comparing content hash against historical versions.

        Returns: (source_version, has_changed)
        """
        content_hash = compute_sha256(content_text)
        excerpt = content_text[:1000] if content_text else ""
        now = datetime.now(timezone.utc)

        # Get latest version for source
        res = await db.execute(
            select(SourceVersion)
            .where(SourceVersion.source_id == source_id)
            .order_by(desc(SourceVersion.retrieved_at))
            .limit(1)
        )
        latest_version = res.scalars().first()

        # Update source timestamps
        source_res = await db.execute(select(Source).where(Source.id == source_id))
        source = source_res.scalars().first()
        if source:
            source.last_seen_at = now
            source.last_verified_at = now

        has_changed = False
        if not latest_version or latest_version.content_hash != content_hash:
            has_changed = bool(latest_version)  # true if was existing and changed
            if source:
                source.content_hash = content_hash

            new_version = SourceVersion(
                source_id=source_id,
                content_hash=content_hash,
                content_excerpt=excerpt,
                retrieved_at=now,
                changed=has_changed,
            )
            db.add(new_version)
            await db.commit()
            await db.refresh(new_version)

            if has_changed and source:
                await event_bus.publish(
                    SourceChanged(
                        source_id=source_id,
                        url=source.url,
                        old_hash=latest_version.content_hash if latest_version else "",
                        new_hash=content_hash,
                    )
                )

            return new_version, has_changed

        await db.commit()
        return latest_version, False
