"""Feature flags client endpoint."""

from typing import Dict
from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.schemas.common import APIResponse
from app.services.feature_flag_service import FeatureFlagService

router = APIRouter(prefix="/flags", tags=["Feature Flags"])


@router.get("", response_model=APIResponse[Dict[str, bool]])
async def get_feature_flags(db: AsyncSession = Depends(get_db)):
    """Fetch active feature flags for client application."""
    flags = await FeatureFlagService.get_all_flags(db)
    return APIResponse(data=flags)
