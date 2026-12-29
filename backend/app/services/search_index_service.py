"""Search Index Sync Service.

Syncs database entities (people, orgs, topics, claims) into search documents for fast querying.
"""

import logging
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.person import Person
from app.models.organization import Organization
from app.models.topic import Topic
from app.repositories.search_repository import PostgresSearchRepository

logger = logging.getLogger(__name__)


class SearchIndexService:
    @staticmethod
    async def rebuild_index(db: AsyncSession) -> int:
        repo = PostgresSearchRepository(db)
        count = 0

        # Index People
        p_res = await db.execute(select(Person).where(Person.is_merged.is_(False)))
        for p in p_res.scalars().all():
            search_text = f"{p.display_name} {p.canonical_name} {p.username or ''} {p.occupation or ''} {p.bio or ''}"
            await repo.index_document(
                entity_type="person",
                entity_id=p.id,
                search_text=search_text,
                metadata={
                    "title": p.display_name,
                    "subtitle": p.occupation,
                    "avatar_url": p.avatar_url,
                    "username": p.username,
                    "location": p.location,
                },
            )
            count += 1

        # Index Organizations
        org_res = await db.execute(select(Organization))
        for org in org_res.scalars().all():
            search_text = f"{org.name} {org.domain or ''} {org.description or ''}"
            await repo.index_document(
                entity_type="organization",
                entity_id=org.id,
                search_text=search_text,
                metadata={
                    "title": org.name,
                    "subtitle": org.domain,
                    "avatar_url": org.logo_url,
                },
            )
            count += 1

        # Index Topics
        topic_res = await db.execute(select(Topic))
        for topic in topic_res.scalars().all():
            search_text = f"{topic.name} {topic.category or ''} {topic.slug or ''}"
            await repo.index_document(
                entity_type="topic",
                entity_id=topic.id,
                search_text=search_text,
                metadata={
                    "title": f"#{topic.name}",
                    "subtitle": topic.category,
                },
            )
            count += 1

        logger.info("Rebuilt search index with %d documents", count)
        return count
