"""Admin master router aggregator."""

from fastapi import APIRouter
from app.api.v1.admin.users import router as users_admin_router
from app.api.v1.admin.research import router as research_admin_router
from app.api.v1.admin.providers import router as providers_admin_router
from app.api.v1.admin.reports import router as reports_admin_router
from app.api.v1.admin.entities import router as entities_admin_router
from app.api.v1.admin.system import router as system_admin_router
from app.api.v1.admin.usage import router as usage_admin_router

admin_router = APIRouter(prefix="/admin", tags=["Admin"])

admin_router.include_router(users_admin_router)
admin_router.include_router(research_admin_router)
admin_router.include_router(providers_admin_router)
admin_router.include_router(reports_admin_router)
admin_router.include_router(entities_admin_router)
admin_router.include_router(system_admin_router)
admin_router.include_router(usage_admin_router)
