"""Interests and Interest Evolution endpoints."""

from typing import List
from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.services.interest_service import InterestService
from app.schemas.common import APIResponse
from app.schemas.interests import InterestRead, InterestEvolution

router = APIRouter(prefix="/people", tags=["Interests"])


@router.get("/{person_id}/interests", response_model=APIResponse[List[InterestRead]])
async def get_person_interests(
    person_id: str,
    db: AsyncSession = Depends(get_db),
):
    """Retrieve verified public interests and topics for a person."""
    service = InterestService(db)
    interests = await service.get_interests(person_id)
    return APIResponse(data=interests)


@router.get("/{person_id}/interests/evolution", response_model=APIResponse[List[InterestEvolution]])
async def get_person_interest_evolution(
    person_id: str,
    db: AsyncSession = Depends(get_db),
):
    """Assess temporal evolution (emerging, stable, declining) of public topics."""
    service = InterestService(db)
    evolution = await service.get_evolution(person_id)
    return APIResponse(data=evolution)
