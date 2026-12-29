"""Source Repository with URL and Hash-based Deduplication."""

from typing import Optional
from sqlalchemy import select, or_
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.source import Source
from app.utils.urls import normalize_url


class SourceRepository:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def get_by_id(self, source_id: str) -> Optional[Source]:
        stmt = select(Source).where(Source.id == source_id)
        result = await self.db.execute(stmt)
        return result.scalar_one_or_none()

    async def find_existing(self, url: str, content_hash: Optional[str] = None) -> Optional[Source]:
        """Find source by normalized URL or identical content hash."""
        norm_url = normalize_url(url)
        conditions = [Source.url == norm_url]
        if content_hash:
            conditions.append(Source.content_hash == content_hash)

        stmt = select(Source).where(or_(*conditions))
        result = await self.db.execute(stmt)
        return result.scalar_one_or_none()

    async def create(self, source: Source) -> Source:
        source.url = normalize_url(source.url)
        self.db.add(source)
        await self.db.flush()
        return source

    async def update(self, source: Source) -> Source:
        await self.db.flush()
        return source
