"""Admin Role-Based Access Control (RBAC) security dependencies."""

from typing import Any, Dict
from fastapi import Depends, HTTPException, Request, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.core.security import get_current_user_required
from app.models.user import User


async def require_moderator(
    request: Request,
    user: Dict[str, Any] = Depends(get_current_user_required),
    db: AsyncSession = Depends(get_db),
) -> Dict[str, Any]:
    """Ensure current caller has at least moderator or admin privileges."""
    user_id = user.get("sub")
    # Check user role in DB
    res = await db.execute(select(User).where(User.id == user_id))
    db_user = res.scalars().first()
    role = db_user.role if db_user else user.get("role", "user")

    if role not in ["moderator", "admin"]:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail={"code": "FORBIDDEN", "message": "Moderator or Admin privileges required."},
        )
    user["role"] = role
    return user


async def require_admin(
    request: Request,
    user: Dict[str, Any] = Depends(get_current_user_required),
    db: AsyncSession = Depends(get_db),
) -> Dict[str, Any]:
    """Ensure current caller has full admin privileges."""
    user_id = user.get("sub")
    res = await db.execute(select(User).where(User.id == user_id))
    db_user = res.scalars().first()
    role = db_user.role if db_user else user.get("role", "user")

    if role != "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail={"code": "FORBIDDEN", "message": "Admin privileges required."},
        )
    user["role"] = role
    return user
