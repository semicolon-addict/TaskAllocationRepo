from datetime import UTC, datetime, timedelta
from uuid import uuid4

import pytest

from app.errors import FailureClass, JobFailure
from app.job_types import JobType
from app.models import ClaimedJob
from app.registry import JobRegistry
from app.retry import RetryPolicy
from app.runner import WorkerRunner


class FakeRepository:
    def __init__(self, job):
        self.job = job
        self.succeeded = False
        self.retry_at = None
        self.dead = False

    async def claim_next(self, **kwargs):
        job, self.job = self.job, None
        return job

    async def heartbeat(self, **kwargs):
        return True

    async def mark_succeeded(self, **kwargs):
        self.succeeded = True

    async def schedule_retry(self, **kwargs):
        self.retry_at = kwargs["available_at"]

    async def dead_letter(self, **kwargs):
        self.dead = True


def make_job() -> ClaimedJob:
    return ClaimedJob(
        id=uuid4(),
        organisation_id=uuid4(),
        job_type=JobType.SEND_NOTIFICATION,
        idempotency_key="notification:1",
        payload={"notification_outbox_id": "1"},
        attempt_count=0,
        max_attempts=8,
        lease_owner="worker",
        lease_expires_at=datetime.now(UTC) + timedelta(minutes=1),
    )


@pytest.mark.asyncio
async def test_runner_marks_success() -> None:
    registry = JobRegistry()

    @registry.register(JobType.SEND_NOTIFICATION)
    async def handler(payload):
        assert payload["notification_outbox_id"] == "1"

    repository = FakeRepository(make_job())
    runner = WorkerRunner(
        worker_id="worker",
        repository=repository,
        registry=registry,
        retry_policy=RetryPolicy(),
    )
    assert await runner.run_once()
    assert repository.succeeded


@pytest.mark.asyncio
async def test_runner_schedules_transient_retry() -> None:
    registry = JobRegistry()

    @registry.register(JobType.SEND_NOTIFICATION)
    async def handler(payload):
        raise JobFailure(FailureClass.TRANSIENT, "temporary")

    repository = FakeRepository(make_job())
    runner = WorkerRunner(
        worker_id="worker",
        repository=repository,
        registry=registry,
        retry_policy=RetryPolicy(),
    )
    await runner.run_once()
    assert repository.retry_at is not None
    assert not repository.dead


@pytest.mark.asyncio
async def test_runner_dead_letters_permanent_failure() -> None:
    registry = JobRegistry()

    @registry.register(JobType.SEND_NOTIFICATION)
    async def handler(payload):
        raise JobFailure(FailureClass.PERMANENT, "rejected")

    repository = FakeRepository(make_job())
    runner = WorkerRunner(
        worker_id="worker",
        repository=repository,
        registry=registry,
        retry_policy=RetryPolicy(),
    )
    await runner.run_once()
    assert repository.dead


@pytest.mark.asyncio
async def test_runner_returns_false_when_queue_empty() -> None:
    repository = FakeRepository(None)
    runner = WorkerRunner(
        worker_id="worker",
        repository=repository,
        registry=JobRegistry(),
        retry_policy=RetryPolicy(),
    )
    assert not await runner.run_once()
