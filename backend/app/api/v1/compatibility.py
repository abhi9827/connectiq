"""Opt-in compatibility preferences and safe public common ground comparison."""

from typing import Any, Dict
from fastapi import APIRouter, Depends
from pydantic import BaseModel, Field
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.core.security import get_current_user_required
from app.models.connection_consent import CompatibilityProfile
from app.schemas.common import APIResponse

router = APIRouter(prefix="/compatibility", tags=["Opt-In Compatibility"])


class CompatibilityProfileUpdate(BaseModel):
    enabled: bool = Field(..., description="Whether user explicitly opted into compatibility comparisons")
    shared_topics: list[str] = Field(default_factory=list, description="Voluntarily specified interest topics")
    media_preferences: Dict[str, Any] = Field(default_factory=dict, description="Voluntarily specified media preferences")
    conversation_preferences: Dict[str, Any] = Field(default_factory=dict, description="Voluntarily specified discussion preferences")


@router.get("/profile", response_model=APIResponse[Dict[str, Any]])
async def get_compatibility_profile(
    user: Dict[str, Any] = Depends(get_current_user_required),
    db: AsyncSession = Depends(get_db),
):
    """Retrieve the user's voluntary opt-in compatibility settings."""
    user_id = user.get("sub")
    res = await db.execute(
        select(CompatibilityProfile).where(CompatibilityProfile.user_id == user_id)
    )
    profile = res.scalars().first()
    if not profile:
        return APIResponse(
            data={
                "enabled": False,
                "shared_topics": [],
                "media_preferences": {},
                "conversation_preferences": {},
            }
        )

    return APIResponse(
        data={
            "id": profile.id,
            "enabled": profile.enabled,
            "shared_topics": profile.shared_topics or [],
            "media_preferences": profile.media_preferences or {},
            "conversation_preferences": profile.conversation_preferences or {},
        }
    )


@router.post("/profile", response_model=APIResponse[Dict[str, Any]])
async def update_compatibility_profile(
    body: CompatibilityProfileUpdate,
    user: Dict[str, Any] = Depends(get_current_user_required),
    db: AsyncSession = Depends(get_db),
):
    """Save or update voluntary opt-in compatibility settings."""
    user_id = user.get("sub")
    res = await db.execute(
        select(CompatibilityProfile).where(CompatibilityProfile.user_id == user_id)
    )
    profile = res.scalars().first()

    if profile:
        profile.enabled = body.enabled
        profile.shared_topics = body.shared_topics
        profile.media_preferences = body.media_preferences
        profile.conversation_preferences = body.conversation_preferences
    else:
        profile = CompatibilityProfile(
            user_id=user_id,
            enabled=body.enabled,
            shared_topics=body.shared_topics,
            media_preferences=body.media_preferences,
            conversation_preferences=body.conversation_preferences,
        )
        db.add(profile)

    await db.commit()
    await db.refresh(profile)

    return APIResponse(
        data={
            "id": profile.id,
            "enabled": profile.enabled,
            "shared_topics": profile.shared_topics or [],
            "media_preferences": profile.media_preferences or {},
            "conversation_preferences": profile.conversation_preferences or {},
        }
    )
