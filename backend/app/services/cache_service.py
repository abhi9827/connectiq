"""API Caching Service.

Provides a database-backed response cache for public provider calls without requiring Redis.
"""

from datetime import datetime, timezone, timedelta
from typing import Any, Dict, Optional
from sqlalchemy import select, and_, delete
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.cache import APICache
from app.utils.hashing import compute_sha256


class CacheService:
    @staticmethod
    async def get(
        db: AsyncSession, provider: str, request_key: str
    ) -> Optional[Dict[str, Any]]:
        req_hash = compute_sha256(request_key)
        now = datetime.now(timezone.utc)

        result = await db.execute(
            select(APICache).where(
                and_(
                    APICache.provider == provider,
                    APICache.request_hash == req_hash,
                    APICache.expires_at > now,
                )
            )
        )
        cached = result.scalars().first()
        return cached.response_json if cached else None

    @staticmethod
    async def set(
        db: AsyncSession,
        provider: str,
        request_key: str,
        response_data: Dict[str, Any],
        ttl_seconds: int = 3600,
    ) -> None:
        req_hash = compute_sha256(request_key)
        now = datetime.now(timezone.utc)
        expires = now + timedelta(seconds=ttl_seconds)

        result = await db.execute(
            select(APICache).where(APICache.request_hash == req_hash)
        )
        existing = result.scalars().first()

        if existing:
            existing.response_json = response_data
            existing.expires_at = expires
        else:
            new_cache = APICache(
                provider=provider,
                request_hash=req_hash,
                response_json=response_data,
                expires_at=expires,
            )
            db.add(new_cache)

        await db.commit()

    @staticmethod
    async def clean_expired(db: AsyncSession) -> int:
        now = datetime.now(timezone.utc)
        stmt = delete(APICache).where(APICache.expires_at <= now)
        result = await db.execute(stmt)
        await db.commit()
        return result.rowcount
