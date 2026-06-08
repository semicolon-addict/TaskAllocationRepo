from datetime import datetime
from typing import Protocol
from uuid import UUID

from app.errors import JobFailure
from app.models import ClaimedJob


class JobRepository(Protocol):
    async def claim_next(
        self, *, worker_id: str, now: datetime, lease_seconds: int
    ) -> ClaimedJob | None: ...

    async def heartbeat(
        self, *, job_id: UUID, worker_id: str, now: datetime, lease_seconds: int
    ) -> bool: ...

    async def mark_succeeded(
        self, *, job_id: UUID, worker_id: str, now: datetime
    ) -> None: ...

    async def schedule_retry(
        self, *, job: ClaimedJob, failure: JobFailure, available_at: datetime
    ) -> None: ...

    async def dead_letter(
        self, *, job: ClaimedJob, failure: JobFailure, now: datetime
    ) -> None: ...
