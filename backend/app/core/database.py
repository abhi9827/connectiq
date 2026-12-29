"""Async Database engine, session maker, and session dependency."""

from typing import AsyncGenerator
from sqlalchemy.ext.asyncio import (
    AsyncSession,
    async_sessionmaker,
    create_async_engine,
)
from app.core.config import settings
from app.core.logging import logger

# Connect arguments (SQLite requires check_same_thread=False)
connect_args = {}
if settings.is_sqlite:
    connect_args = {"check_same_thread": False}

# Async engine
engine = create_async_engine(
    settings.DATABASE_URL,
    echo=settings.DEBUG and not settings.APP_ENV == "production",
    future=True,
    connect_args=connect_args,
)

# Async session factory
AsyncSessionLocal = async_sessionmaker(
    bind=engine,
    class_=AsyncSession,
    expire_on_commit=False,
    autocommit=False,
    autoflush=False,
)


async def get_db() -> AsyncGenerator[AsyncSession, None]:
    """Dependency that yields an async database session per request."""
    async with AsyncSessionLocal() as session:
        try:
            yield session
            await session.commit()
        except Exception:
            await session.rollback()
            raise
        finally:
            await session.close()


async def init_db() -> None:
    """Initialize database tables. Used in development and testing."""
    from app.models.base import Base
    # Import all models to ensure they are registered with Base metadata
    import app.models  # noqa: F401

    logger.info("Initializing database tables...")
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    logger.info("Database tables initialized successfully.")
