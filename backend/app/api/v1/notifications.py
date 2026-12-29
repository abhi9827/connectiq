"""Notifications endpoints."""

from typing import Any, Dict, List
from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.core.security import get_current_user
from app.models.saved import Notification
from app.schemas.common import APIResponse
from app.schemas.saved import NotificationRead

router = APIRouter(prefix="/notifications", tags=["Notifications"])


@router.get("", response_model=APIResponse[List[NotificationRead]])
async def list_notifications(
    user: Dict[str, Any] = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Retrieve in-app notifications for authenticated user."""
    user_id = user.get("sub", "")
    stmt = select(Notification).where(Notification.user_id == user_id).order_by(Notification.created_at.desc())
    res = await db.execute(stmt)
    notifications = res.scalars().all()
    return APIResponse(data=[NotificationRead.model_validate(n) for n in notifications])


@router.patch("/{notification_id}/read", response_model=APIResponse[Dict[str, bool]])
async def mark_notification_read(
    notification_id: str,
    user: Dict[str, Any] = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Mark a notification as read."""
    user_id = user.get("sub", "")
    stmt = select(Notification).where(Notification.id == notification_id, Notification.user_id == user_id)
    n = (await db.execute(stmt)).scalar_one_or_none()
    if n:
        n.is_read = True
        await db.commit()
    return APIResponse(data={"success": True})
