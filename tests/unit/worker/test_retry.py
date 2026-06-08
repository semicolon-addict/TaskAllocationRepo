from app.errors import FailureClass, JobFailure
from app.retry import RetryPolicy


def test_retry_backoff_is_bounded_and_deterministic() -> None:
    policy = RetryPolicy(max_attempts=8, maximum_delay_seconds=900)
    failure = JobFailure(FailureClass.TRANSIENT, "temporary")
    first = policy.delay_seconds(attempt_number=4, stable_key="job-1", failure=failure)
    second = policy.delay_seconds(attempt_number=4, stable_key="job-1", failure=failure)
    assert first == second
    assert 1 <= first <= 900


def test_validation_failure_is_not_retryable() -> None:
    policy = RetryPolicy()
    failure = JobFailure(FailureClass.VALIDATION, "bad payload")
    assert not policy.should_retry(attempt_number=1, failure=failure)
