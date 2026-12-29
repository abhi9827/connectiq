"""Content and publication endpoints."""

from typing import List
from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.models.content import Content
from app.schemas.common import APIResponse
from app.schemas.content import ContentRead

router = APIRouter(prefix="/people", tags=["Content"])


@router.get("/{person_id}/content", response_model=APIResponse[List[ContentRead]])
async def get_person_content(
    person_id: str,
    db: AsyncSession = Depends(get_db),
):
    """Retrieve public content (articles, posts, repositories) authored by this person."""
    stmt = select(Content).where(Content.author_person_id == person_id).order_by(Content.published_at.desc())
    result = await db.execute(stmt)
    items = result.scalars().all()
    return APIResponse(data=[ContentRead.model_validate(c) for c in items])
