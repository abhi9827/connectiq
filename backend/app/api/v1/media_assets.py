"""Media Assets and Moderation endpoints."""

from typing import Any, Dict, List, Optional
from fastapi import APIRouter, Depends, status
from pydantic import BaseModel, Field
from sqlalchemy import select, and_
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.core.security import get_current_user_optional
from app.models.media_asset import MediaAsset
from app.schemas.common import APIResponse

router = APIRouter(prefix="/media-assets", tags=["Media Assets"])


class MediaAssetCreate(BaseModel):
    person_id: Optional[str] = None
    source_id: Optional[str] = None
    provider: str = Field(..., description="Provider source (e.g. youtube, github, user_upload)")
    source_url: str = Field(..., description="Direct public URL of media asset")
    media_type: str = Field("image", description="image, avatar, banner, document")
    mime_type: Optional[str] = None
    width: Optional[int] = None
    height: Optional[int] = None
    thumbnail_url: Optional[str] = None
    visibility: str = Field("public", description="public, authorized, user_provided, limited, unavailable")


class MediaAssetRead(BaseModel):
    id: str
    person_id: Optional[str] = None
    source_id: Optional[str] = None
    provider: str
    source_url: str
    media_type: str
    mime_type: Optional[str] = None
    width: Optional[int] = None
    height: Optional[int] = None
    thumbnail_url: Optional[str] = None
    visibility: str
    moderation_status: str
    created_at: str

    model_config = {"from_attributes": True}


@router.get("/person/{person_id}", response_model=APIResponse[List[Dict[str, Any]]])
async def get_person_media_assets(
    person_id: str,
    db: AsyncSession = Depends(get_db),
):
    """Retrieve verified and approved media assets for a given person."""
    res = await db.execute(
        select(MediaAsset).where(
            and_(
                MediaAsset.person_id == person_id,
                MediaAsset.moderation_status == "approved",
                MediaAsset.visibility.in_(["public", "user_provided"]),
            )
        )
    )
    assets = res.scalars().all()
    results = [
        {
            "id": a.id,
            "person_id": a.person_id,
            "source_id": a.source_id,
            "provider": a.provider,
            "source_url": a.source_url,
            "thumbnail_url": a.thumbnail_url or a.source_url,
            "media_type": a.media_type,
            "mime_type": a.mime_type,
            "width": a.width,
            "height": a.height,
            "visibility": a.visibility,
            "image_status": "verified" if a.source_id else "unverified_source",
            "moderation_status": a.moderation_status,
            "retrieved_at": a.created_at.isoformat() if a.created_at else None,
        }
        for a in assets
    ]
    return APIResponse(data=results)


@router.post("", response_model=APIResponse[Dict[str, Any]], status_code=status.HTTP_201_CREATED)
async def create_media_asset(
    body: MediaAssetCreate,
    user: Optional[Dict[str, Any]] = Depends(get_current_user_optional),
    db: AsyncSession = Depends(get_db),
):
    """Register a new media asset reference."""
    # If user provided image, set moderation to pending initially
    mod_status = "pending" if body.visibility == "user_provided" else "approved"

    asset = MediaAsset(
        person_id=body.person_id,
        source_id=body.source_id,
        provider=body.provider,
        source_url=body.source_url,
        media_type=body.media_type,
        mime_type=body.mime_type,
        width=body.width,
        height=body.height,
        thumbnail_url=body.thumbnail_url,
        visibility=body.visibility,
        moderation_status=mod_status,
    )
    db.add(asset)
    await db.commit()
    await db.refresh(asset)

    return APIResponse(
        data={
            "id": asset.id,
            "provider": asset.provider,
            "source_url": asset.source_url,
            "visibility": asset.visibility,
            "moderation_status": asset.moderation_status,
            "created_at": asset.created_at.isoformat(),
        }
    )
