"""Job Queue abstraction and Local in-process queue implementation.

Enables asynchronous background jobs without requiring Redis or Celery.
"""

from abc import ABC, abstractmethod
import asyncio
import logging
from typing import Any, Callable, Coroutine, Dict

logger = logging.getLogger(__name__)


class JobQueue(ABC):
    """Abstract Job Queue interface."""

    @abstractmethod
    async def enqueue(
        self,
        job_id: str,
        task_func: Callable[..., Coroutine[Any, Any, Any]],
        *args: Any,
        **kwargs: Any,
    ) -> str:
        """Enqueue a background job."""
        pass

    @abstractmethod
    async def cancel(self, job_id: str) -> bool:
        """Request cancellation of a running or queued job."""
        pass

    @abstractmethod
    def is_running(self, job_id: str) -> bool:
        """Check if a job is currently active."""
        pass


class LocalJobQueue(JobQueue):
    """Local asyncio-based background job queue."""

    def __init__(self) -> None:
        self._active_tasks: Dict[str, asyncio.Task[Any]] = {}
        self._cancellation_requests: set[str] = set()

    async def enqueue(
        self,
        job_id: str,
        task_func: Callable[..., Coroutine[Any, Any, Any]],
        *args: Any,
        **kwargs: Any,
    ) -> str:
        async def _wrapper() -> None:
            try:
                await task_func(*args, **kwargs)
            except asyncio.CancelledError:
                logger.info("Job %s was cancelled.", job_id)
            except Exception as e:
                logger.error("Job %s failed with exception: %s", job_id, e, exc_info=True)
            finally:
                self._active_tasks.pop(job_id, None)
                self._cancellation_requests.discard(job_id)

        task = asyncio.create_task(_wrapper())
        self._active_tasks[job_id] = task
        logger.info("Enqueued job %s on LocalJobQueue", job_id)
        return job_id

    async def cancel(self, job_id: str) -> bool:
        self._cancellation_requests.add(job_id)
        task = self._active_tasks.get(job_id)
        if task and not task.done():
            task.cancel()
            logger.info("Requested cancellation for active job %s", job_id)
            return True
        return False

    def is_running(self, job_id: str) -> bool:
        task = self._active_tasks.get(job_id)
        return task is not None and not task.done()

    def is_cancel_requested(self, job_id: str) -> bool:
        return job_id in self._cancellation_requests


# Singleton instance
job_queue = LocalJobQueue()
