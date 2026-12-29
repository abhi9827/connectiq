"""Admin Provider Health and Management endpoints."""

from typing import Any, Dict
from fastapi import APIRouter, Depends
from pydantic import BaseModel
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.api.v1.admin.security import require_admin
from app.core.database import get_db
from app.models.usage import ProviderUsage
from app.schemas.common import APIResponse
from app.services.feature_flag_service import FeatureFlagService
from app.services.health_service import HealthService

router = APIRouter(prefix="/providers", tags=["Admin - Providers"])


class ProviderToggleRequest(BaseModel):
    enabled: bool


@router.get("", response_model=APIResponse[Dict[str, Any]])
async def list_providers_status(
    admin: Dict[str, Any] = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """Inspect all provider statuses and health metrics (secrets are never exposed)."""
    health_map = await HealthService.get_provider_health(db)

    # Get usage counts
    res = await db.execute(select(ProviderUsage))
    usages = res.scalars().all()
    usage_summary = {}
    for u in usages:
        if u.provider not in usage_summary:
            usage_summary[u.provider] = {"requests": 0, "failures": 0}
        usage_summary[u.provider]["requests"] += u.request_count
        usage_summary[u.provider]["failures"] += u.failure_count

    return APIResponse(
        data={
            "provider_health": health_map,
            "provider_usage": usage_summary,
        }
    )


@router.post("/{provider}/toggle", response_model=APIResponse[Dict[str, Any]])
async def toggle_provider(
    provider: str,
    body: ProviderToggleRequest,
    admin: Dict[str, Any] = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """Enable or disable a provider across all research jobs."""
    flag_key = f"{provider}_research"
    flag = await FeatureFlagService.set_flag(
        db, key=flag_key, enabled=body.enabled, description=f"Toggle for {provider} provider"
    )
    return APIResponse(data={"provider": provider, "enabled": flag.enabled})
