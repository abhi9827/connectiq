"""Provider Registry and Factory."""

from sqlalchemy.dialects.postgresql import Any
from typing import Dict, List, Optional
import os
import yaml
from app.core.config import settings
from app.core.logging import logger
from app.providers.base import BaseProvider
from app.providers.mock import MockProvider
from app.providers.github import GitHubProvider
from app.providers.youtube import YouTubeProvider
from app.providers.web import WebProvider
from app.providers.reddit import RedditProvider
from app.providers.restricted import (
    LinkedInProvider,
    InstagramProvider,
    FacebookProvider,
)


class ProviderRegistry:
    """Manages active data providers and routes requests according to configuration."""

    def __init__(self):
        self._providers: Dict[str, BaseProvider] = {}
        self._config: Dict[str, Any] = {}
        self._load_config()
        self._initialize_providers()

    def _load_config(self) -> None:
        config_path = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(__file__))), "providers.yaml")
        if os.path.exists(config_path):
            try:
                with open(config_path, "r", encoding="utf-8") as f:
                    data = yaml.safe_load(f)
                    self._config = data.get("providers", {})
            except Exception as e:
                logger.warning(f"Could not load providers.yaml: {e}")

    def _initialize_providers(self) -> None:
        # If running in mock mode, always register MockProvider
        if settings.PROVIDER_MODE == "mock":
            mock_p = MockProvider()
            self._providers["mock"] = mock_p
            self._providers["github"] = mock_p
            self._providers["youtube"] = mock_p
            self._providers["web"] = mock_p
            self._providers["reddit"] = mock_p
            logger.info("ProviderRegistry initialized in MOCK mode (100% free, fictional data).")
            return

        # Real mode initialization
        self._providers["github"] = GitHubProvider()
        self._providers["youtube"] = YouTubeProvider()
        self._providers["web"] = WebProvider()
        self._providers["reddit"] = RedditProvider()
        self._providers["linkedin"] = LinkedInProvider()
        self._providers["instagram"] = InstagramProvider()
        self._providers["facebook"] = FacebookProvider()
        logger.info("ProviderRegistry initialized in REAL mode.")

    def get_provider(self, name: str) -> Optional[BaseProvider]:
        """Get provider by name (e.g. 'github', 'youtube', 'web', 'mock')."""
        return self._providers.get(name.lower())

    def get_available_providers(self) -> List[str]:
        """Return list of enabled provider names."""
        return list(self._providers.keys())


provider_registry = ProviderRegistry()
