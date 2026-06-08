from dataclasses import dataclass
from enum import StrEnum


class FailureClass(StrEnum):
    TRANSIENT = "TRANSIENT"
    RATE_LIMITED = "RATE_LIMITED"
    CONFLICT_RECONCILE = "CONFLICT_RECONCILE"
    VALIDATION = "VALIDATION"
    AUTHENTICATION = "AUTHENTICATION"
    SECURITY = "SECURITY"
    PERMANENT = "PERMANENT"


@dataclass
class JobFailure(Exception):
    failure_class: FailureClass
    message: str
    retry_after_seconds: int | None = None

    @property
    def retryable(self) -> bool:
        return self.failure_class in {
            FailureClass.TRANSIENT,
            FailureClass.RATE_LIMITED,
            FailureClass.CONFLICT_RECONCILE,
        }
