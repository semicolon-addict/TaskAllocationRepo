from datetime import UTC, datetime
from uuid import uuid4

from app.job_types import JobType
from app.models import ClaimedJob, JobStatus


def test_claimed_job_and_status_are_typed() -> None:
    job = ClaimedJob(
        id=uuid4(),
        organisation_id=None,
        job_type=JobType.CLOSE_CASE,
        idempotency_key="case:1",
        payload={},
        attempt_count=0,
        max_attempts=4,
        lease_owner="worker",
        lease_expires_at=datetime.now(UTC),
    )
    assert job.job_type is JobType.CLOSE_CASE
    assert JobStatus.DEAD_LETTER.value == "DEAD_LETTER"
