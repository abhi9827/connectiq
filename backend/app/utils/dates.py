"""Date and Freshness assessment utilities."""

from datetime import datetime, timezone
from typing import Optional
from app.core.config import settings


def calculate_freshness(dt: Optional[datetime]) -> str:
    """
    Calculate freshness string:
    - fresh: < settings.FRESHNESS_FRESH_DAYS (default 7 days)
    - recent: settings.FRESHNESS_FRESH_DAYS to settings.FRESHNESS_RECENT_DAYS (default 30 days)
    - stale: > settings.FRESHNESS_RECENT_DAYS
    - unknown: if dt is None
    """
    if dt is None:
        return "unknown"

    now = datetime.now(timezone.utc)
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)

    delta = now - dt
    days = delta.days

    if days < 0:
        return "fresh"
    elif days <= settings.FRESHNESS_FRESH_DAYS:
        return "fresh"
    elif days <= settings.FRESHNESS_RECENT_DAYS:
        return "recent"
    else:
        return "stale"
