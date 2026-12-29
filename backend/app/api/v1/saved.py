"""Saved public profiles and sources endpoints."""

from typing import Any, Dict, List
from fastapi import APIRouter, Depends, status
from sqlalchemy import select, delete
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.core.security import get_current_user
from app.models.saved import SavedPerson, SavedSource
from app.schemas.common import APIResponse
from app.schemas.saved import SavedPersonRead, SavedSourceRead

router = APIRouter(prefix="/saved", tags=["Saved Items"])


@router.get("/people", response_model=APIResponse[List[SavedPersonRead]])
async def list_saved_people(
    user: Dict[str, Any] = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """List public profiles saved by current user."""
    user_id = user.get("sub", "")
    stmt = select(SavedPerson).where(SavedPerson.user_id == user_id).order_by(SavedPerson.created_at.desc())
    res = await db.execute(stmt)
    items = res.scalars().all()
    return APIResponse(data=[SavedPersonRead.model_validate(p) for p in items])


@router.post("/people/{person_id}", response_model=APIResponse[SavedPersonRead], status_code=status.HTTP_201_CREATED)
async def save_person(
    person_id: str,
    user: Dict[str, Any] = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Save a public profile to user collection."""
    user_id = user.get("sub", "")
    stmt = select(SavedPerson).where(SavedPerson.user_id == user_id, SavedPerson.person_id == person_id)
    existing = (await db.execute(stmt)).scalar_one_or_none()
    if existing:
        return APIResponse(data=SavedPersonRead.model_validate(existing))

    saved = SavedPerson(user_id=user_id, person_id=person_id)
    db.add(saved)
    await db.commit()
    await db.refresh(saved)
    return APIResponse(data=SavedPersonRead.model_validate(saved))


@router.delete("/people/{person_id}", status_code=status.HTTP_204_NO_CONTENT)
async def remove_saved_person(
    person_id: str,
    user: Dict[str, Any] = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Remove a saved public profile from user collection."""
    user_id = user.get("sub", "")
    stmt = delete(SavedPerson).where(SavedPerson.user_id == user_id, SavedPerson.person_id == person_id)
    await db.execute(stmt)
    await db.commit()


@router.get("/sources", response_model=APIResponse[List[SavedSourceRead]])
async def list_saved_sources(
    user: Dict[str, Any] = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """List public sources saved by current user."""
    user_id = user.get("sub", "")
    stmt = select(SavedSource).where(SavedSource.user_id == user_id).order_by(SavedSource.created_at.desc())
    res = await db.execute(stmt)
    items = res.scalars().all()
    return APIResponse(data=[SavedSourceRead.model_validate(s) for s in items])


@router.post("/sources/{source_id}", response_model=APIResponse[SavedSourceRead], status_code=status.HTTP_201_CREATED)
async def save_source(
    source_id: str,
    user: Dict[str, Any] = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Save a public source to user collection."""
    user_id = user.get("sub", "")
    stmt = select(SavedSource).where(SavedSource.user_id == user_id, SavedSource.source_id == source_id)
    existing = (await db.execute(stmt)).scalar_one_or_none()
    if existing:
        return APIResponse(data=SavedSourceRead.model_validate(existing))

    saved = SavedSource(user_id=user_id, source_id=source_id)
    db.add(saved)
    await db.commit()
    await db.refresh(saved)
    return APIResponse(data=SavedSourceRead.model_validate(saved))


@router.delete("/sources/{source_id}", status_code=status.HTTP_204_NO_CONTENT)
async def remove_saved_source(
    source_id: str,
    user: Dict[str, Any] = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Remove a saved source from user collection."""
    user_id = user.get("sub", "")
    stmt = delete(SavedSource).where(SavedSource.user_id == user_id, SavedSource.source_id == source_id)
    await db.execute(stmt)
    await db.commit()
