"""Comparison and Common Ground endpoints."""

from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.services.comparison_service import ComparisonService
from app.schemas.common import APIResponse
from app.schemas.compare import ComparisonResponse, CommonGroundResponse

router = APIRouter(tags=["Compare & Common Ground"])


@router.get("/compare", response_model=APIResponse[ComparisonResponse])
async def compare_two_people(
    person_a: str = Query(..., description="UUID of first person"),
    person_b: str = Query(..., description="UUID of second person"),
    db: AsyncSession = Depends(get_db),
):
    """Compare two public profiles: common ground, differences, and data coverage."""
    service = ComparisonService(db)
    res = await service.compare_people(person_a, person_b)
    return APIResponse(data=res)


@router.get("/people/{person_a}/common-ground/{person_b}", response_model=APIResponse[CommonGroundResponse])
async def get_common_ground(
    person_a: str,
    person_b: str,
    db: AsyncSession = Depends(get_db),
):
    """Analyze shared public organizations, schools, topics, and events."""
    service = ComparisonService(db)
    res = await service.get_common_ground(person_a, person_b)
    return APIResponse(data=res)
