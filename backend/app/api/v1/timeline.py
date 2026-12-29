"""Timeline endpoints."""

from datetime import datetime
from typing import List, Optional
from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.services.timeline_service import TimelineService
from app.schemas.common import APIResponse
from app.schemas.timeline import TimelineEventRead

router = APIRouter(prefix="/people", tags=["Timeline"])


@router.get("/{person_id}/timeline", response_model=APIResponse[List[TimelineEventRead]])
async def get_person_timeline(
    person_id: str,
    order: str = Query("desc", pattern="^(asc|desc)$"),
    from_date: Optional[datetime] = Query(None),
    to_date: Optional[datetime] = Query(None),
    db: AsyncSession = Depends(get_db),
):
    """Retrieve chronological public events for a person."""
    service = TimelineService(db)
    events = await service.get_timeline(
        person_id=person_id,
        order=order,
        from_date=from_date,
        to_date=to_date,
    )
    return APIResponse(data=events)
