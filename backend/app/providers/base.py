"""Base provider abstraction and result envelope."""

from abc import ABC, abstractmethod
from datetime import datetime, timezone
from typing import Any, Dict, List, Optional
from pydantic import BaseModel, Field


class ProviderResult(BaseModel):
    provider: str
    success: bool
    data: Dict[str, Any] = Field(default_factory=dict)
    sources: List[Dict[str, Any]] = Field(default_factory=list)
    errors: List[str] = Field(default_factory=list)
    rate_limit: Optional[Dict[str, Any]] = None
    retrieved_at: datetime = Field(default_factory=lambda: datetime.now(timezone.utc))


class BaseProvider(ABC):
    """Abstract base class for all LinkLens public data providers."""

    def __init__(self, name: str):
        self.name = name

    @abstractmethod
    async def search_person(self, query: str) -> List[ProviderResult]:
        """Search for public profiles matching the query string."""
        pass

    @abstractmethod
    async def get_person(self, identifier: str) -> ProviderResult:
        """Fetch normalized public data for a specific identifier."""
        pass

    @abstractmethod
    async def get_profile(self, username: str) -> ProviderResult:
        """Fetch profile information for a username."""
        pass

    @abstractmethod
    async def get_content(self, identifier: str) -> ProviderResult:
        """Fetch public content produced by this identifier."""
        pass

    @abstractmethod
    async def get_connections(self, identifier: str) -> ProviderResult:
        """Fetch public connections or collaborations for this identifier."""
        pass

    @abstractmethod
    async def get_sources(self, identifier: str) -> ProviderResult:
        """Fetch raw source metadata for provenance tracking."""
        pass
