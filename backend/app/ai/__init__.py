"""AI package exports and factory."""

from app.core.config import settings
from app.ai.base import BaseAIProvider, AIResponse
from app.ai.mock import MockAIProvider
from app.ai.ollama import OllamaAIProvider


def get_ai_provider() -> BaseAIProvider:
    """Return active AI provider based on settings."""
    if settings.AI_PROVIDER == "ollama":
        return OllamaAIProvider()
    return MockAIProvider()


__all__ = [
    "BaseAIProvider",
    "AIResponse",
    "MockAIProvider",
    "OllamaAIProvider",
    "get_ai_provider",
]
