"""Usage Budget and Cost Control Service.

Enforces configurable daily user quotas and tracks external provider API consumption.
"""

from datetime import datetime, timezone, timedelta
from typing import Optional, Tuple
from sqlalchemy import select, and_
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.usage import UsageLimit, UsageCounter, ProviderUsage

DEFAULT_TIER_LIMITS = {
    "searches": 100,
    "research": 5,
    "ai_questions": 20,
    "source_fetches": 200,
}


def _today_bounds() -> Tuple[datetime, datetime]:
    now = datetime.now(timezone.utc)
    start = now.replace(hour=0, minute=0, second=0, microsecond=0)
    end = start + timedelta(days=1)
    return start, end


class UsageBudgetService:
    @staticmethod
    async def get_limit(
        db: AsyncSession, tier: str, resource_type: str
    ) -> int:
        result = await db.execute(
            select(UsageLimit).where(
                and_(UsageLimit.tier == tier, UsageLimit.resource_type == resource_type)
            )
        )
        limit_row = result.scalars().first()
        if limit_row:
            return limit_row.daily_limit
        return DEFAULT_TIER_LIMITS.get(resource_type, 50)

    @staticmethod
    async def check_and_reserve_quota(
        db: AsyncSession,
        user_id: Optional[str],
        resource_type: str,
        tier: str = "free",
    ) -> Tuple[bool, Optional[str], int, int]:
        """Check if user has remaining quota and increment usage counter.

        Returns: (allowed, error_code, current_count, daily_limit)
        """
        if not user_id:
            # Anonymous / dev guest quota
            user_id = "anonymous_guest"

        limit = await UsageBudgetService.get_limit(db, tier, resource_type)
        start_of_day, end_of_day = _today_bounds()

        result = await db.execute(
            select(UsageCounter).where(
                and_(
                    UsageCounter.user_id == user_id,
                    UsageCounter.resource_type == resource_type,
                    UsageCounter.reset_at > datetime.now(timezone.utc),
                )
            )
        )
        counter = result.scalars().first()

        if not counter:
            counter = UsageCounter(
                user_id=user_id,
                resource_type=resource_type,
                count=1,
                period_start=start_of_day,
                reset_at=end_of_day,
            )
            db.add(counter)
            await db.commit()
            return True, None, 1, limit

        if counter.count >= limit:
            return False, "DAILY_LIMIT_REACHED", counter.count, limit

        counter.count += 1
        await db.commit()
        return True, None, counter.count, limit

    @staticmethod
    async def record_provider_usage(
        db: AsyncSession,
        provider: str,
        endpoint: str,
        user_id: Optional[str] = None,
        success: bool = True,
        rate_limit_remaining: Optional[int] = None,
    ) -> ProviderUsage:
        start_of_day, end_of_day = _today_bounds()

        result = await db.execute(
            select(ProviderUsage).where(
                and_(
                    ProviderUsage.provider == provider,
                    ProviderUsage.endpoint == endpoint,
                    ProviderUsage.user_id == user_id,
                    ProviderUsage.period_end > datetime.now(timezone.utc),
                )
            )
        )
        usage = result.scalars().first()

        if not usage:
            usage = ProviderUsage(
                provider=provider,
                user_id=user_id,
                endpoint=endpoint,
                request_count=1,
                success_count=1 if success else 0,
                failure_count=0 if success else 1,
                rate_limit_remaining=rate_limit_remaining,
                period_start=start_of_day,
                period_end=end_of_day,
            )
            db.add(usage)
        else:
            usage.request_count += 1
            if success:
                usage.success_count += 1
            else:
                usage.failure_count += 1
            if rate_limit_remaining is not None:
                usage.rate_limit_remaining = rate_limit_remaining

        await db.commit()
        return usage
