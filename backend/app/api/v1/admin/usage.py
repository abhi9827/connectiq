"""Admin Usage and Limits configuration endpoints."""

from typing import Any, Dict, List
from fastapi import APIRouter, Depends, Query
from pydantic import BaseModel, Field
from sqlalchemy import select, and_
from sqlalchemy.ext.asyncio import AsyncSession
from app.api.v1.admin.security import require_admin
from app.core.database import get_db
from app.models.usage import UsageLimit, UsageCounter
from app.schemas.common import APIResponse

router = APIRouter(prefix="/usage", tags=["Admin - Usage"])


class LimitSetRequest(BaseModel):
    tier: str = Field(..., description="free, pro, enterprise")
    resource_type: str = Field(..., description="searches, research, ai_questions, source_fetches")
    daily_limit: int = Field(..., ge=1)


@router.get("/counters", response_model=APIResponse[List[Dict[str, Any]]])
async def list_usage_counters(
    limit: int = Query(50, ge=1, le=100),
    admin: Dict[str, Any] = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """Inspect active user usage counters for current billing/reset windows."""
    res = await db.execute(select(UsageCounter).limit(limit))
    counters = res.scalars().all()
    results = [
        {
            "id": c.id,
            "user_id": c.user_id,
            "resource_type": c.resource_type,
            "count": c.count,
            "period_start": c.period_start.isoformat(),
            "reset_at": c.reset_at.isoformat(),
        }
        for c in counters
    ]
    return APIResponse(data=results)


@router.get("/limits", response_model=APIResponse[List[Dict[str, Any]]])
async def list_tier_limits(
    admin: Dict[str, Any] = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """List daily usage thresholds by tier."""
    res = await db.execute(select(UsageLimit))
    limits = res.scalars().all()
    results = [
        {
            "id": lim.id,
            "tier": lim.tier,
            "resource_type": lim.resource_type,
            "daily_limit": lim.daily_limit,
        }
        for lim in limits
    ]
    return APIResponse(data=results)


@router.post("/limits", response_model=APIResponse[Dict[str, Any]])
async def set_tier_limit(
    body: LimitSetRequest,
    admin: Dict[str, Any] = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """Configure or update daily limit for a specific tier and resource."""
    res = await db.execute(
        select(UsageLimit).where(
            and_(
                UsageLimit.tier == body.tier,
                UsageLimit.resource_type == body.resource_type,
            )
        )
    )
    limit_row = res.scalars().first()
    if limit_row:
        limit_row.daily_limit = body.daily_limit
    else:
        limit_row = UsageLimit(
            tier=body.tier,
            resource_type=body.resource_type,
            daily_limit=body.daily_limit,
        )
        db.add(limit_row)

    await db.commit()
    await db.refresh(limit_row)
    return APIResponse(
        data={
            "tier": limit_row.tier,
            "resource_type": limit_row.resource_type,
            "daily_limit": limit_row.daily_limit,
        }
    )
