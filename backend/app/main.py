"""Main FastAPI Application for LinkLens Backend."""

from contextlib import asynccontextmanager
import time
import uuid
from typing import AsyncGenerator
from fastapi import FastAPI, Request, status
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from starlette.exceptions import HTTPException as StarletteHTTPException

from app.api.router import api_router
from app.core.config import settings
from app.core.database import init_db
from app.core.exceptions import LinkLensException
from app.core.logging import logger
from app.schemas.common import ErrorDetail, ErrorResponse, ResponseMeta


# Simple in-memory rate limiting tracker (token bucket / window count per IP)
_rate_limit_state = {}


@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncGenerator[None, None]:
    """Startup and shutdown lifespan events."""
    logger.info("Starting up LinkLens Backend...")
    # Initialize database tables
    try:
        await init_db()
        logger.info("Database schema verified.")
    except Exception as e:
        logger.error(f"Database initialization error: {e}")
    yield
    logger.info("Shutting down LinkLens Backend...")


app = FastAPI(
    title=settings.APP_NAME,
    description=(
        "Public-information research, connection-analysis, and evidence-grounded intelligence platform. "
        "Built strictly around public/authorized information, provenance, and privacy."
    ),
    version="1.0.0",
    lifespan=lifespan,
    docs_url="/docs",
    redoc_url="/redoc",
)

# CORS Middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.ALLOWED_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.middleware("http")
async def request_middleware(request: Request, call_next):
    """
    Middleware for:
    - Generating unique request_id
    - Request timing & structured logging
    - Rate limit enforcement
    """
    request_id = request.headers.get("X-Request-ID") or str(uuid.uuid4())
    start_time = time.time()

    # Rate limiting enforcement
    client_ip = request.client.host if request.client else "unknown"
    path = request.url.path

    if "/api/v1/search" in path:
        now = time.time()
        key = f"{client_ip}:search"
        timestamps = [t for t in _rate_limit_state.get(key, []) if now - t < 60]
        if len(timestamps) >= settings.RATE_LIMIT_SEARCH_PER_MINUTE:
            return JSONResponse(
                status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                content=ErrorResponse(
                    error=ErrorDetail(
                        code="RATE_LIMIT_EXCEEDED",
                        message="Search rate limit exceeded. Please wait a moment.",
                        details={"limit_per_minute": settings.RATE_LIMIT_SEARCH_PER_MINUTE},
                    ),
                    meta=ResponseMeta(request_id=request_id),
                ).model_dump(),
            )
        timestamps.append(now)
        _rate_limit_state[key] = timestamps

    response = await call_next(request)

    duration_ms = round((time.time() - start_time) * 1000, 2)
    response.headers["X-Request-ID"] = request_id
    response.headers["X-Response-Time-MS"] = str(duration_ms)

    # Structured request logging
    logger.info(
        f"{request.method} {request.url.path} - {response.status_code} ({duration_ms}ms)",
        extra={
            "request_id": request_id,
            "endpoint": request.url.path,
            "duration_ms": duration_ms,
            "status_code": response.status_code,
        },
    )

    return response


# Global Exception Handlers
@app.exception_handler(LinkLensException)
async def linklens_exception_handler(request: Request, exc: LinkLensException):
    request_id = request.headers.get("X-Request-ID") or str(uuid.uuid4())
    logger.warning(f"LinkLensException: {exc.code} - {exc.message}")
    return JSONResponse(
        status_code=exc.status_code,
        content=ErrorResponse(
            error=ErrorDetail(code=exc.code, message=exc.message, details=exc.details),
            meta=ResponseMeta(request_id=request_id),
        ).model_dump(),
    )


@app.exception_handler(RequestValidationError)
async def validation_exception_handler(request: Request, exc: RequestValidationError):
    request_id = request.headers.get("X-Request-ID") or str(uuid.uuid4())
    logger.warning(f"Validation error on {request.url.path}: {exc.errors()}")
    return JSONResponse(
        status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
        content=ErrorResponse(
            error=ErrorDetail(
                code="VALIDATION_ERROR",
                message="Invalid request payload or parameters.",
                details={"errors": exc.errors()},
            ),
            meta=ResponseMeta(request_id=request_id),
        ).model_dump(),
    )


@app.exception_handler(StarletteHTTPException)
async def http_exception_handler(request: Request, exc: StarletteHTTPException):
    request_id = request.headers.get("X-Request-ID") or str(uuid.uuid4())
    return JSONResponse(
        status_code=exc.status_code,
        content=ErrorResponse(
            error=ErrorDetail(code="HTTP_ERROR", message=str(exc.detail)),
            meta=ResponseMeta(request_id=request_id),
        ).model_dump(),
    )


@app.exception_handler(Exception)
async def generic_exception_handler(request: Request, exc: Exception):
    request_id = request.headers.get("X-Request-ID") or str(uuid.uuid4())
    logger.error(f"Unhandled server error on {request.url.path}: {str(exc)}", exc_info=True)
    return JSONResponse(
        status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
        content=ErrorResponse(
            error=ErrorDetail(
                code="INTERNAL_SERVER_ERROR",
                message="An unexpected server error occurred. Please try again later.",
            ),
            meta=ResponseMeta(request_id=request_id),
        ).model_dump(),
    )


# Health check
@app.get("/health", tags=["Health"])
async def health_check():
    from app.core.database import AsyncSessionLocal
    from app.services.health_service import HealthService
    try:
        async with AsyncSessionLocal() as session:
            health = await HealthService.get_system_health(session)
    except Exception:
        health = {"status": "degraded", "api": "healthy", "database": "unavailable", "worker": "unavailable"}
    health.update({
        "app": settings.APP_NAME,
        "env": settings.APP_ENV,
        "version": "1.0.0",
        "provider_mode": settings.PROVIDER_MODE,
        "ai_provider": settings.AI_PROVIDER,
    })
    return health



# Include main API router
app.include_router(api_router)
