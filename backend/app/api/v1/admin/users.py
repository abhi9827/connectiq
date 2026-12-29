"""Admin User Management endpoints."""

from datetime import datetime, timezone
from typing import Any, Dict, List
from fastapi import APIRouter, Depends, HTTPException, Query
from pydantic import BaseModel, Field
from sqlalchemy import select, desc
from sqlalchemy.ext.asyncio import AsyncSession
from app.api.v1.admin.security import require_admin
from app.core.database import get_db
from app.models.user import User
from app.schemas.common import APIResponse

router = APIRouter(prefix="/users", tags=["Admin - Users"])


class RoleUpdateRequest(BaseModel):
    role: str = Field(..., description="user, moderator, admin")


@router.get("", response_model=APIResponse[List[Dict[str, Any]]])
async def list_users(
    limit: int = Query(50, ge=1, le=100),
    admin: Dict[str, Any] = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """List registered application users with their assigned roles."""
    res = await db.execute(
        select(User).order_by(desc(User.last_active_at)).limit(limit)
    )
    users = res.scalars().all()
    results = [
        {
            "id": u.id,
            "email": u.email,
            "display_name": u.display_name,
            "role": u.role,
            "is_deleted": u.deleted_at is not None,
            "last_active_at": u.last_active_at.isoformat(),
        }
        for u in users
    ]
    return APIResponse(data=results)


@router.patch("/{user_id}/role", response_model=APIResponse[Dict[str, Any]])
async def update_user_role(
    user_id: str,
    body: RoleUpdateRequest,
    admin: Dict[str, Any] = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """Update user role (user, moderator, admin)."""
    if body.role not in ["user", "moderator", "admin"]:
        raise HTTPException(status_code=400, detail="Invalid role specified.")

    res = await db.execute(select(User).where(User.id == user_id))
    user = res.scalars().first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found.")

    user.role = body.role
    await db.commit()
    return APIResponse(data={"id": user.id, "email": user.email, "role": user.role})


@router.delete("/{user_id}", response_model=APIResponse[Dict[str, Any]])
async def soft_delete_user(
    user_id: str,
    admin: Dict[str, Any] = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """Soft delete a user account."""
    res = await db.execute(select(User).where(User.id == user_id))
    user = res.scalars().first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found.")

    user.deleted_at = datetime.now(timezone.utc)
    await db.commit()
    return APIResponse(data={"id": user.id, "deleted": True})
