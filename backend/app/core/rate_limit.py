"""Rate Limiting abstraction and In-Memory implementation.

Protects auth, search, research, AI, reports, and provider requests without requiring Redis.
"""

from abc import ABC, abstractmethod
from collections import defaultdict
import logging
import time
from typing import Dict, List, Tuple
from fastapi import HTTPException, Request, status

logger = logging.getLogger(__name__)


class RateLimiter(ABC):
    """Abstract Rate Limiter interface."""

    @abstractmethod
    async def is_rate_limited(
        self, key: str, max_requests: int, window_seconds: int
    ) -> Tuple[bool, int, int]:
        """Check if request exceeds rate limit.

        Returns: (is_limited, remaining_requests, reset_after_seconds)
        """
        pass


class InMemoryRateLimiter(RateLimiter):
    """Sliding-window in-memory rate limiter."""

    def __init__(self) -> None:
        self._requests: Dict[str, List[float]] = defaultdict(list)

    async def is_rate_limited(
        self, key: str, max_requests: int, window_seconds: int
    ) -> Tuple[bool, int, int]:
        now = time.time()
        window_start = now - window_seconds

        # Filter out timestamps outside window
        timestamps = [t for t in self._requests[key] if t > window_start]
        self._requests[key] = timestamps

        if len(timestamps) >= max_requests:
            oldest_request = timestamps[0]
            reset_after = max(1, int(oldest_request + window_seconds - now))
            return True, 0, reset_after

        # Record this request
        self._requests[key].append(now)
        remaining = max_requests - len(self._requests[key])
        return False, remaining, window_seconds


# Global singleton
rate_limiter = InMemoryRateLimiter()


def rate_limit(max_requests: int = 60, window_seconds: int = 60):
    """FastAPI dependency to rate limit by client IP / user identifier."""

    async def _rate_limiter_dependency(request: Request) -> None:
        # Identify by authenticated user ID if present, otherwise by client IP
        user_id = getattr(request.state, "user_id", None)
        client_ip = request.client.host if request.client else "unknown"
        key = f"rl:{user_id or client_ip}:{request.url.path}"

        limited, remaining, reset_after = await rate_limiter.is_rate_limited(
            key, max_requests, window_seconds
        )
        if limited:
            raise HTTPException(
                status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                detail={
                    "code": "RATE_LIMITED",
                    "message": f"Rate limit exceeded. Try again in {reset_after} seconds.",
                    "reset_after_seconds": reset_after,
                },
                headers={"Retry-After": str(reset_after)},
            )

    return _rate_limiter_dependency
