"""Health monitoring endpoints."""

from typing import Dict
from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.schemas.common import APIResponse
from app.services.health_service import HealthService

router = APIRouter(prefix="/health", tags=["Health"])


@router.get("", response_model=APIResponse[Dict[str, str]])
async def get_system_health(db: AsyncSession = Depends(get_db)):
    """System health check across API, Database, Worker, and Storage."""
    health = await HealthService.get_system_health(db)
    return APIResponse(data=health)


@router.get("/providers", response_model=APIResponse[Dict[str, str]])
async def get_provider_health(db: AsyncSession = Depends(get_db)):
    """Provider health monitoring returning status for GitHub, YouTube, Web, LinkedIn, etc."""
    providers = await HealthService.get_provider_health(db)
    return APIResponse(data=providers)
