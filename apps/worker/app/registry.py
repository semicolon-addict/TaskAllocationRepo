from collections.abc import Awaitable, Callable
from typing import Any

from app.job_types import JobType

JobHandler = Callable[[dict[str, Any]], Awaitable[None]]


class JobRegistry:
    def __init__(self) -> None:
        self._handlers: dict[JobType, JobHandler] = {}

    def register(self, job_type: JobType) -> Callable[[JobHandler], JobHandler]:
        def decorator(handler: JobHandler) -> JobHandler:
            if job_type in self._handlers:
                raise ValueError(f"handler already registered for {job_type}")
            self._handlers[job_type] = handler
            return handler
        return decorator

    def resolve(self, job_type: JobType) -> JobHandler:
        try:
            return self._handlers[job_type]
        except KeyError as exc:
            raise LookupError(f"no handler registered for {job_type}") from exc

    def registered_types(self) -> frozenset[JobType]:
        return frozenset(self._handlers)


registry = JobRegistry()
