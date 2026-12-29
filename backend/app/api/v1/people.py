"""People management and profile retrieval endpoints."""

from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.services.people_service import PeopleService
from app.schemas.common import APIResponse, PaginatedResponse
from app.schemas.people import (
    PersonRead,
    PersonDetail,
    PersonCoverage,
    PersonExplanation,
)

router = APIRouter(prefix="/people", tags=["People"])


@router.get("", response_model=PaginatedResponse[PersonRead])
async def list_people(
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    db: AsyncSession = Depends(get_db),
):
    """Retrieve paginated list of public person profiles."""
    service = PeopleService(db)
    people = await service.list_people(page=page, page_size=page_size)
    total = await service.count_people()

    return PaginatedResponse(
        items=[PersonRead.model_validate(p) for p in people],
        page=page,
        page_size=page_size,
        total=total,
        has_next=(page * page_size) < total,
    )


@router.get("/{person_id}", response_model=APIResponse[PersonDetail])
async def get_person_profile(
    person_id: str,
    db: AsyncSession = Depends(get_db),
):
    """Retrieve full public dossier and verified claims for a person."""
    service = PeopleService(db)
    person = await service.get_person(person_id)
    return APIResponse(data=PersonDetail.model_validate(person))


@router.post("/search", response_model=PaginatedResponse[PersonRead])
async def search_people(
    query: str = Query(..., min_length=1),
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    db: AsyncSession = Depends(get_db),
):
    """Search public people by name, username, occupation, or bio."""
    service = PeopleService(db)
    people = await service.search_people(query=query, page=page, page_size=page_size)
    return PaginatedResponse(
        items=[PersonRead.model_validate(p) for p in people],
        page=page,
        page_size=page_size,
        total=len(people),
        has_next=False,
    )


@router.get("/{person_id}/coverage", response_model=APIResponse[PersonCoverage])
async def get_person_coverage(
    person_id: str,
    db: AsyncSession = Depends(get_db),
):
    """Return objective public data coverage metrics for this person."""
    service = PeopleService(db)
    coverage = await service.get_coverage(person_id)
    return APIResponse(data=coverage)


@router.get("/{person_id}/explanation", response_model=APIResponse[PersonExplanation])
async def get_person_explanation(
    person_id: str,
    db: AsyncSession = Depends(get_db),
):
    """Return structured, evidence-backed reasons explaining why this person is indexed."""
    service = PeopleService(db)
    explanation = await service.get_explanation(person_id)
    return APIResponse(data=explanation)
