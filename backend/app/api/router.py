"""Master API v1 Router aggregator."""

from fastapi import APIRouter
from app.api.v1.auth import router as auth_router
from app.api.v1.people import router as people_router
from app.api.v1.search import router as search_router
from app.api.v1.connections import router as connections_router
from app.api.v1.timeline import router as timeline_router
from app.api.v1.interests import router as interests_router
from app.api.v1.content import router as content_router
from app.api.v1.media import router as media_router
from app.api.v1.sources import router as sources_router
from app.api.v1.evidence import router as evidence_router
from app.api.v1.research import router as research_router
from app.api.v1.ai import router as ai_router
from app.api.v1.compare import router as compare_router
from app.api.v1.discovery import router as discovery_router
from app.api.v1.saved import router as saved_router
from app.api.v1.notifications import router as notifications_router
from app.api.v1.reports import router as reports_router
from app.api.v1.privacy import router as privacy_router
from app.api.v1.workspaces import router as workspaces_router
from app.api.v1.health import router as health_router
from app.api.v1.flags import router as flags_router
from app.api.v1.compatibility import router as compatibility_router
from app.api.v1.media_assets import router as media_assets_router
from app.api.v1.admin.router import admin_router
from app.api.v1.analyze import router as analyze_router
api_router = APIRouter(prefix="/api/v1")

api_router.include_router(auth_router)
api_router.include_router(people_router)
api_router.include_router(search_router)
api_router.include_router(connections_router)
api_router.include_router(timeline_router)
api_router.include_router(interests_router)
api_router.include_router(content_router)
api_router.include_router(media_router)
api_router.include_router(sources_router)
api_router.include_router(evidence_router)
api_router.include_router(research_router)
api_router.include_router(ai_router)
api_router.include_router(compare_router)
api_router.include_router(discovery_router)
api_router.include_router(saved_router)
api_router.include_router(notifications_router)
api_router.include_router(reports_router)
api_router.include_router(privacy_router)
api_router.include_router(workspaces_router)
api_router.include_router(health_router)
api_router.include_router(flags_router)
api_router.include_router(compatibility_router)
api_router.include_router(media_assets_router)
api_router.include_router(admin_router)
api_router.include_router(analyze_router)

