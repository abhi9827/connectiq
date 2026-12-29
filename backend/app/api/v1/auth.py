"""Authentication routes."""

from typing import Any, Dict
from fastapi import APIRouter, Depends
from app.core.security import get_current_user
from app.schemas.common import APIResponse

router = APIRouter(prefix="/auth", tags=["Auth"])


@router.get("/me", response_model=APIResponse[Dict[str, Any]])
async def get_current_user_profile(user: Dict[str, Any] = Depends(get_current_user)):
    """Return authenticated Supabase user profile."""
    return APIResponse(
        data={
            "user_id": user.get("sub"),
            "email": user.get("email"),
            "role": user.get("role", "authenticated"),
        }
    )
