"""Universal search across people, organizations, places, topics, and content."""

from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.services.search_service import SearchService
from app.schemas.common import APIResponse
from app.schemas.search import SearchResponse

router = APIRouter(prefix="/search", tags=["Search"])


@router.get("", response_model=APIResponse[SearchResponse])
async def universal_search(
    q: str = Query(..., min_length=1, description="Universal search query"),
    limit: int = Query(25, ge=1, le=100),
    db: AsyncSession = Depends(get_db),
):
    """Multi-entity search across people, organizations, places, topics, and content."""
    service = SearchService(db)
    result = await service.search(query=q, limit=limit)
    return APIResponse(data=result)
