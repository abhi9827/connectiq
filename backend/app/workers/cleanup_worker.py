"""Scheduled cleanup worker.

Runs maintenance tasks:
- Purges expired API cache entries
- Fails stale research jobs that timed out
- Rebuilds and syncs search document indices
- Detects stale/expired sources

Execute locally or via cron:
python -m app.workers.cleanup_worker
"""

import asyncio
from datetime import datetime, timezone, timedelta
import logging
import sys
from sqlalchemy import select, update
from app.core.database import AsyncSessionLocal
from app.models.research import ResearchProject
from app.models.source import Source
from app.services.cache_service import CacheService
from app.services.search_index_service import SearchIndexService

logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s")
logger = logging.getLogger(__name__)


async def run_cleanup() -> None:
    logger.info("Starting LinkLens cleanup worker job...")

    async with AsyncSessionLocal() as db:
        # 1. Purge expired cache
        purged_cache = await CacheService.clean_expired(db)
        logger.info("Cleaned %d expired API cache records", purged_cache)

        # 2. Mark stuck research projects as failed
        stale_threshold = datetime.now(timezone.utc) - timedelta(hours=6)
        stuck_res = await db.execute(
            select(ResearchProject).where(
                ResearchProject.status.in_(["queued", "discovering", "fetching", "normalizing"]),
                ResearchProject.started_at < stale_threshold,
            )
        )
        stuck_jobs = stuck_res.scalars().all()
        for job in stuck_jobs:
            job.status = "failed"
            job.error = "Job timed out and was cleaned up by maintenance worker."
            job.completed_at = datetime.now(timezone.utc)
        await db.commit()
        logger.info("Cleaned %d stale research projects", len(stuck_jobs))

        # 3. Mark sources beyond expires_at
        now = datetime.now(timezone.utc)
        await db.execute(
            update(Source)
            .where(Source.expires_at <= now)
            .values(visibility="limited")
        )
        await db.commit()

        # 4. Recalculate search documents
        indexed_count = await SearchIndexService.rebuild_index(db)
        logger.info("Rebuilt search index with %d documents", indexed_count)

    logger.info("LinkLens cleanup worker completed successfully.")


if __name__ == "__main__":
    try:
        asyncio.run(run_cleanup())
    except Exception as e:
        logger.error("Cleanup worker failed: %s", e, exc_info=True)
        sys.exit(1)
