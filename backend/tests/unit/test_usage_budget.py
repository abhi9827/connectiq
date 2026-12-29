"""Unit tests for UsageBudgetService."""

import pytest
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.usage import UsageLimit
from app.services.usage_budget_service import UsageBudgetService


@pytest.mark.asyncio
async def test_usage_budget_reservation_and_limits(db_session: AsyncSession):
    # Set limit to 2 for research
    limit = UsageLimit(tier="free", resource_type="research", daily_limit=2)
    db_session.add(limit)
    await db_session.commit()

    user_id = "test-user-budget-123"

    # Request 1: allowed
    allowed_1, err_1, count_1, lim_1 = await UsageBudgetService.check_and_reserve_quota(
        db_session, user_id=user_id, resource_type="research"
    )
    assert allowed_1 is True
    assert count_1 == 1
    assert lim_1 == 2

    # Request 2: allowed
    allowed_2, err_2, count_2, lim_2 = await UsageBudgetService.check_and_reserve_quota(
        db_session, user_id=user_id, resource_type="research"
    )
    assert allowed_2 is True
    assert count_2 == 2

    # Request 3: exceeded
    allowed_3, err_3, count_3, lim_3 = await UsageBudgetService.check_and_reserve_quota(
        db_session, user_id=user_id, resource_type="research"
    )
    assert allowed_3 is False
    assert err_3 == "DAILY_LIMIT_REACHED"


@pytest.mark.asyncio
async def test_record_provider_usage(db_session: AsyncSession):
    usage = await UsageBudgetService.record_provider_usage(
        db_session,
        provider="github",
        endpoint="/users/test",
        user_id="user-xyz",
        success=True,
        rate_limit_remaining=4950,
    )
    assert usage.provider == "github"
    assert usage.request_count == 1
    assert usage.success_count == 1
    assert usage.rate_limit_remaining == 4950
