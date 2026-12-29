"""Media endpoints."""

from typing import List
from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.models.media import Media
from app.schemas.common import APIResponse
from app.schemas.content import MediaRead

router = APIRouter(prefix="/people", tags=["Media"])


@router.get("/{person_id}/media", response_model=APIResponse[List[MediaRead]])
async def get_person_media(
    person_id: str,
    db: AsyncSession = Depends(get_db),
):
    """Retrieve public media items (YouTube videos, podcasts, media mentions) for this person."""
    stmt = select(Media).where(Media.person_id == person_id).order_by(Media.published_at.desc())
    result = await db.execute(stmt)
    items = result.scalars().all()
    return APIResponse(data=[MediaRead.model_validate(m) for m in items])
