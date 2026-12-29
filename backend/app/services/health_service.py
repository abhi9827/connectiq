"""Health and Provider Monitoring Service."""

from datetime import datetime, timezone, timedelta
from typing import Dict
from sqlalchemy import text, select, and_
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.usage import ProviderUsage
from app.services.feature_flag_service import FeatureFlagService
from app.core.queue import job_queue


class HealthService:
    @staticmethod
    async def check_database(db: AsyncSession) -> str:
        try:
            await db.execute(text("SELECT 1"))
            return "healthy"
        except Exception:
            return "unavailable"

    @staticmethod
    def check_worker() -> str:
        # Check if local queue is initialized and active
        return "healthy" if job_queue is not None else "unavailable"

    @staticmethod
    async def get_system_health(db: AsyncSession) -> Dict[str, str]:
        db_status = await HealthService.check_database(db)
        worker_status = HealthService.check_worker()
        storage_status = "healthy"

        overall = "healthy"
        if db_status != "healthy":
            overall = "unhealthy"
        elif worker_status != "healthy":
            overall = "degraded"

        return {
            "status": overall,
            "api": "healthy",
            "database": db_status,
            "worker": worker_status,
            "storage": storage_status,
        }

    @staticmethod
    async def get_provider_health(db: AsyncSession) -> Dict[str, str]:
        providers = ["github", "youtube", "web", "linkedin", "mock"]
        statuses: Dict[str, str] = {}
        now = datetime.now(timezone.utc)
        yesterday = now - timedelta(days=1)

        for provider in providers:
            flag_key = f"{provider}_research"
            is_enabled = await FeatureFlagService.is_enabled(db, flag_key, default=(provider != "linkedin"))
            if not is_enabled:
                statuses[provider] = "disabled"
                continue

            # Query recent failures
            res = await db.execute(
                select(ProviderUsage).where(
                    and_(
                        ProviderUsage.provider == provider,
                        ProviderUsage.created_at >= yesterday,
                    )
                )
            )
            usages = res.scalars().all()
            if not usages:
                statuses[provider] = "healthy"
                continue

            total_reqs = sum(u.request_count for u in usages)
            failures = sum(u.failure_count for u in usages)

            if total_reqs > 0:
                failure_rate = failures / total_reqs
                if failure_rate > 0.8:
                    statuses[provider] = "unavailable"
                elif failure_rate > 0.3:
                    statuses[provider] = "degraded"
                else:
                    statuses[provider] = "healthy"
            else:
                statuses[provider] = "healthy"

        return statuses
