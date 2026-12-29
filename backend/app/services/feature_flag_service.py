"""Feature Flag Service.

Enables dynamic operational toggles for features like third-party providers,
multi-hop graphs, and AI endpoints without requiring frontend changes.
"""

from typing import Dict, Optional
from sqlalchemy import select, and_
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.feature_flag import FeatureFlag

DEFAULT_FLAGS = {
    "youtube_research": True,
    "github_research": True,
    "web_research": True,
    "ai_answers": True,
    "three_hop_graph": True,
    "discovery": True,
    "relationship_context": True,
    "comparison": True,
    "ollama_ai": True,
}


class FeatureFlagService:
    @staticmethod
    async def is_enabled(
        db: AsyncSession,
        key: str,
        environment: str = "production",
        default: bool = True,
    ) -> bool:
        result = await db.execute(
            select(FeatureFlag).where(
                and_(FeatureFlag.key == key, FeatureFlag.environment == environment)
            )
        )
        flag = result.scalars().first()
        if flag is not None:
            return flag.enabled
        return DEFAULT_FLAGS.get(key, default)

    @staticmethod
    async def get_all_flags(
        db: AsyncSession, environment: str = "production"
    ) -> Dict[str, bool]:
        result = await db.execute(
            select(FeatureFlag).where(FeatureFlag.environment == environment)
        )
        db_flags = {flag.key: flag.enabled for flag in result.scalars().all()}
        # Merge defaults with DB flags
        merged = dict(DEFAULT_FLAGS)
        merged.update(db_flags)
        return merged

    @staticmethod
    async def set_flag(
        db: AsyncSession,
        key: str,
        enabled: bool,
        description: Optional[str] = None,
        environment: str = "production",
    ) -> FeatureFlag:
        result = await db.execute(
            select(FeatureFlag).where(
                and_(FeatureFlag.key == key, FeatureFlag.environment == environment)
            )
        )
        flag = result.scalars().first()
        if flag:
            flag.enabled = enabled
            if description:
                flag.description = description
        else:
            flag = FeatureFlag(
                key=key,
                enabled=enabled,
                description=description,
                environment=environment,
            )
            db.add(flag)

        await db.commit()
        await db.refresh(flag)
        return flag
