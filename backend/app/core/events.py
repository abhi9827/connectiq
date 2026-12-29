"""Internal event abstraction and in-process event bus.

Allows decoupled publish/subscribe architecture without introducing Kafka/RabbitMQ.
"""

from abc import ABC, abstractmethod
from dataclasses import dataclass, field
from datetime import datetime, timezone
import logging
from typing import Any, Callable, Coroutine, Dict, List, Type

logger = logging.getLogger(__name__)


def utc_now() -> datetime:
    return datetime.now(timezone.utc)


@dataclass
class BaseEvent:
    occurred_at: datetime = field(default_factory=utc_now)


@dataclass
class ResearchStarted(BaseEvent):
    research_id: str = ""
    query: str = ""
    user_id: str | None = None


@dataclass
class ResearchProgress(BaseEvent):
    research_id: str = ""
    progress: int = 0
    current_step: str = ""


@dataclass
class SourceDiscovered(BaseEvent):
    source_id: str = ""
    provider: str = ""
    url: str = ""


@dataclass
class SourceChanged(BaseEvent):
    source_id: str = ""
    url: str = ""
    old_hash: str = ""
    new_hash: str = ""


@dataclass
class EvidenceCreated(BaseEvent):
    evidence_id: str = ""
    source_id: str = ""
    person_id: str | None = None


@dataclass
class ClaimCreated(BaseEvent):
    claim_id: str = ""
    subject_person_id: str = ""
    claim_type: str = ""


@dataclass
class ClaimConflictDetected(BaseEvent):
    person_id: str = ""
    claim_type: str = ""
    conflicting_claim_ids: List[str] = field(default_factory=list)


@dataclass
class ConnectionCreated(BaseEvent):
    connection_id: str = ""
    from_person_id: str = ""
    to_person_id: str = ""


@dataclass
class ResearchCompleted(BaseEvent):
    research_id: str = ""
    person_ids: List[str] = field(default_factory=list)
    source_count: int = 0


@dataclass
class ResearchFailed(BaseEvent):
    research_id: str = ""
    error_message: str = ""


@dataclass
class ReportCreated(BaseEvent):
    report_id: str = ""
    user_id: str | None = None
    target_type: str = ""
    target_id: str = ""
    reason: str = ""


EventHandler = Callable[[BaseEvent], Coroutine[Any, Any, None]]


class EventBus(ABC):
    """Abstract Event Bus interface."""

    @abstractmethod
    def subscribe(self, event_type: Type[BaseEvent], handler: EventHandler) -> None:
        """Register an event handler for a specific event type."""
        pass

    @abstractmethod
    async def publish(self, event: BaseEvent) -> None:
        """Publish an event to all subscribed listeners."""
        pass


class InProcessEventBus(EventBus):
    """Lightweight in-memory asynchronous Event Bus."""

    def __init__(self) -> None:
        self._subscribers: Dict[Type[BaseEvent], List[EventHandler]] = {}

    def subscribe(self, event_type: Type[BaseEvent], handler: EventHandler) -> None:
        if event_type not in self._subscribers:
            self._subscribers[event_type] = []
        self._subscribers[event_type].append(handler)

    async def publish(self, event: BaseEvent) -> None:
        event_type = type(event)
        handlers = self._subscribers.get(event_type, [])
        for handler in handlers:
            try:
                await handler(event)
            except Exception as e:
                logger.error(
                    "Error executing event handler %s for event %s: %s",
                    handler.__name__,
                    event_type.__name__,
                    e,
                    exc_info=True,
                )


# Global singleton instance for in-process events
event_bus = InProcessEventBus()
