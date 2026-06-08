import hashlib
from dataclasses import dataclass

from app.errors import FailureClass, JobFailure


@dataclass(frozen=True)
class RetryPolicy:
    max_attempts: int = 8
    initial_delay_seconds: int = 5
    multiplier: float = 2.0
    maximum_delay_seconds: int = 900
    jitter_fraction: float = 0.20

    def delay_seconds(self, *, attempt_number: int, stable_key: str, failure: JobFailure) -> int:
        if failure.failure_class == FailureClass.RATE_LIMITED and failure.retry_after_seconds:
            return min(failure.retry_after_seconds, 3600)
        raw = min(
            self.maximum_delay_seconds,
            int(self.initial_delay_seconds * (self.multiplier ** max(0, attempt_number - 1))),
        )
        digest = hashlib.sha256(f"{stable_key}:{attempt_number}".encode()).digest()
        normalized = int.from_bytes(digest[:2], "big") / 65535
        jitter = (normalized * 2 - 1) * self.jitter_fraction
        return max(1, int(raw * (1 + jitter)))

    def should_retry(self, *, attempt_number: int, failure: JobFailure) -> bool:
        return failure.retryable and attempt_number < self.max_attempts
