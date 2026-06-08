from datetime import UTC, datetime, timedelta

from app.errors import FailureClass, JobFailure
from app.models import ClaimedJob
from app.registry import JobRegistry
from app.repository import JobRepository
from app.retry import RetryPolicy


class WorkerRunner:
    def __init__(
        self,
        *,
        worker_id: str,
        repository: JobRepository,
        registry: JobRegistry,
        retry_policy: RetryPolicy,
        lease_seconds: int = 60,
    ) -> None:
        self.worker_id = worker_id
        self.repository = repository
        self.registry = registry
        self.retry_policy = retry_policy
        self.lease_seconds = lease_seconds

    async def run_once(self) -> bool:
        now = datetime.now(UTC)
        job = await self.repository.claim_next(
            worker_id=self.worker_id,
            now=now,
            lease_seconds=self.lease_seconds,
        )
        if job is None:
            return False

        try:
            await self.registry.resolve(job.job_type)(job.payload)
        except JobFailure as failure:
            await self._handle_failure(job, failure, now)
        # maintainability-approved: broad-exception-boundary; converted to redacted typed failure
        except Exception as exc:
            await self._handle_failure(
                job,
                JobFailure(FailureClass.TRANSIENT, type(exc).__name__),
                now,
            )
        else:
            await self.repository.mark_succeeded(
                job_id=job.id,
                worker_id=self.worker_id,
                now=now,
            )
        return True

    async def _handle_failure(
        self,
        job: ClaimedJob,
        failure: JobFailure,
        now: datetime,
    ) -> None:
        attempt = job.attempt_count + 1
        if self.retry_policy.should_retry(attempt_number=attempt, failure=failure):
            delay = self.retry_policy.delay_seconds(
                attempt_number=attempt,
                stable_key=job.idempotency_key,
                failure=failure,
            )
            await self.repository.schedule_retry(
                job=job,
                failure=failure,
                available_at=now + timedelta(seconds=delay),
            )
        else:
            await self.repository.dead_letter(job=job, failure=failure, now=now)
