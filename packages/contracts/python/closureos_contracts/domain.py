from enum import StrEnum
from typing import Mapping, TypeVar


class CaseStatus(StrEnum):
    DRAFT = "DRAFT"
    SCHEDULED = "SCHEDULED"
    ACTIVE = "ACTIVE"
    WAITING_ON_EMPLOYEE = "WAITING_ON_EMPLOYEE"
    IN_CLEARANCE = "IN_CLEARANCE"
    EXCEPTION_RAISED = "EXCEPTION_RAISED"
    FINAL_REVIEW = "FINAL_REVIEW"
    DOCUMENTS_PENDING = "DOCUMENTS_PENDING"
    SETTLEMENT_PENDING = "SETTLEMENT_PENDING"
    READY_FOR_CLOSURE = "READY_FOR_CLOSURE"
    CLOSED = "CLOSED"
    ARCHIVED = "ARCHIVED"
    CANCELLED = "CANCELLED"


class TaskStatus(StrEnum):
    NOT_STARTED = "NOT_STARTED"
    READY = "READY"
    IN_PROGRESS = "IN_PROGRESS"
    WAITING = "WAITING"
    SUBMITTED = "SUBMITTED"
    APPROVED = "APPROVED"
    REJECTED = "REJECTED"
    RETURNED = "RETURNED"
    WAIVED = "WAIVED"
    EXPIRED = "EXPIRED"
    CANCELLED = "CANCELLED"


class ApprovalDecision(StrEnum):
    APPROVED = "APPROVED"
    REJECTED = "REJECTED"
    RETURNED = "RETURNED"
    ABSTAINED = "ABSTAINED"
    CANCELLED = "CANCELLED"


class ExceptionStatus(StrEnum):
    OPEN = "OPEN"
    IN_REMEDIATION = "IN_REMEDIATION"
    RESOLVED = "RESOLVED"
    WAIVED = "WAIVED"
    CANCELLED = "CANCELLED"


class DocumentStatus(StrEnum):
    DRAFT = "DRAFT"
    GENERATING = "GENERATING"
    GENERATED = "GENERATED"
    VALIDATING = "VALIDATING"
    UNDER_REVIEW = "UNDER_REVIEW"
    APPROVED = "APPROVED"
    SIGNING = "SIGNING"
    SIGNED = "SIGNED"
    RELEASED = "RELEASED"
    SUPERSEDED = "SUPERSEDED"
    REVOKED = "REVOKED"
    FAILED = "FAILED"


class NotificationStatus(StrEnum):
    PENDING = "PENDING"
    CLAIMED = "CLAIMED"
    SENT = "SENT"
    FAILED = "FAILED"
    SUPPRESSED = "SUPPRESSED"
    DEAD_LETTER = "DEAD_LETTER"


CASE_TRANSITIONS: Mapping[CaseStatus, frozenset[CaseStatus]] = {
    CaseStatus.DRAFT: frozenset({CaseStatus.SCHEDULED, CaseStatus.ACTIVE, CaseStatus.CANCELLED}),
    CaseStatus.SCHEDULED: frozenset({CaseStatus.ACTIVE, CaseStatus.CANCELLED}),
    CaseStatus.ACTIVE: frozenset({
        CaseStatus.WAITING_ON_EMPLOYEE, CaseStatus.IN_CLEARANCE,
        CaseStatus.EXCEPTION_RAISED, CaseStatus.CANCELLED,
    }),
    CaseStatus.WAITING_ON_EMPLOYEE: frozenset({
        CaseStatus.ACTIVE, CaseStatus.IN_CLEARANCE, CaseStatus.EXCEPTION_RAISED,
    }),
    CaseStatus.IN_CLEARANCE: frozenset({
        CaseStatus.WAITING_ON_EMPLOYEE, CaseStatus.EXCEPTION_RAISED,
        CaseStatus.FINAL_REVIEW, CaseStatus.SETTLEMENT_PENDING,
    }),
    CaseStatus.EXCEPTION_RAISED: frozenset({
        CaseStatus.IN_CLEARANCE, CaseStatus.FINAL_REVIEW, CaseStatus.CANCELLED,
    }),
    CaseStatus.SETTLEMENT_PENDING: frozenset({
        CaseStatus.FINAL_REVIEW, CaseStatus.EXCEPTION_RAISED,
    }),
    CaseStatus.FINAL_REVIEW: frozenset({
        CaseStatus.DOCUMENTS_PENDING, CaseStatus.IN_CLEARANCE, CaseStatus.EXCEPTION_RAISED,
    }),
    CaseStatus.DOCUMENTS_PENDING: frozenset({
        CaseStatus.READY_FOR_CLOSURE, CaseStatus.EXCEPTION_RAISED,
    }),
    CaseStatus.READY_FOR_CLOSURE: frozenset({
        CaseStatus.CLOSED, CaseStatus.EXCEPTION_RAISED,
    }),
    CaseStatus.CLOSED: frozenset({CaseStatus.ARCHIVED, CaseStatus.ACTIVE}),
    CaseStatus.ARCHIVED: frozenset(),
    CaseStatus.CANCELLED: frozenset(),
}

TASK_TRANSITIONS: Mapping[TaskStatus, frozenset[TaskStatus]] = {
    TaskStatus.NOT_STARTED: frozenset({TaskStatus.READY, TaskStatus.WAIVED, TaskStatus.CANCELLED}),
    TaskStatus.READY: frozenset({
        TaskStatus.IN_PROGRESS, TaskStatus.WAITING, TaskStatus.WAIVED,
        TaskStatus.EXPIRED, TaskStatus.CANCELLED,
    }),
    TaskStatus.IN_PROGRESS: frozenset({
        TaskStatus.WAITING, TaskStatus.SUBMITTED, TaskStatus.RETURNED,
        TaskStatus.CANCELLED,
    }),
    TaskStatus.WAITING: frozenset({
        TaskStatus.READY, TaskStatus.IN_PROGRESS, TaskStatus.CANCELLED,
    }),
    TaskStatus.SUBMITTED: frozenset({
        TaskStatus.APPROVED, TaskStatus.REJECTED, TaskStatus.RETURNED,
    }),
    TaskStatus.RETURNED: frozenset({TaskStatus.IN_PROGRESS, TaskStatus.CANCELLED}),
    TaskStatus.REJECTED: frozenset({TaskStatus.RETURNED, TaskStatus.CANCELLED}),
    TaskStatus.APPROVED: frozenset(),
    TaskStatus.WAIVED: frozenset(),
    TaskStatus.EXPIRED: frozenset({TaskStatus.READY, TaskStatus.CANCELLED}),
    TaskStatus.CANCELLED: frozenset(),
}

StatusT = TypeVar("StatusT", bound=StrEnum)


def assert_transition(
    current: StatusT,
    target: StatusT,
    allowed: Mapping[StatusT, frozenset[StatusT]],
) -> None:
    if target not in allowed[current]:
        raise ValueError(f"invalid transition: {current} -> {target}")
