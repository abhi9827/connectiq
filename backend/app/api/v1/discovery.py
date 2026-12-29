"""Discovery endpoints."""

from typing import Any, Dict, List
from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.services.discovery_service import DiscoveryService
from app.schemas.common import APIResponse

router = APIRouter(prefix="/discovery", tags=["Discovery"])


@router.get("", response_model=APIResponse[List[Dict[str, Any]]])
async def get_discoveries(
    limit: int = Query(10, ge=1, le=50),
    db: AsyncSession = Depends(get_db),
):
    """Recommend public profiles based on objective public overlaps and graph centrality."""
    service = DiscoveryService(db)
    discoveries = await service.get_discoveries(limit=limit)
    return APIResponse(data=discoveries)
