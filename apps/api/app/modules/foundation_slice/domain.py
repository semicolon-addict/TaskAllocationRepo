from dataclasses import dataclass
from datetime import date
from enum import StrEnum
from typing import Any


class PrincipalType(StrEnum):
    INTERNAL = "internal"
    FORMER_EMPLOYEE = "former_employee"
    SERVICE = "service"


class SliceErrorCode(StrEnum):
    DENIED = "DENIED"
    CONFLICT = "CONFLICT"
    NOT_FOUND = "NOT_FOUND"
    VALIDATION = "VALIDATION"


class SliceError(Exception):
    def __init__(self, code: SliceErrorCode, message: str) -> None:
        self.code = code
        super().__init__(message)


@dataclass(frozen=True)
class Principal:
    organisation_id: str
    user_id: str
    principal_type: PrincipalType
    permissions: frozenset[str]
    employee_id: str | None = None

    def has_permission(self, permission: str) -> bool:
        return permission in self.permissions


@dataclass(frozen=True)
class EmployeeRecord:
    employee_id: str
    organisation_id: str
    employee_number: str
    full_name: str
    designation: str
    employment_type: str
    legal_entity_id: str
    department_id: str | None
    location_id: str | None
    manager_employee_id: str | None
    manager_user_id: str | None
    joining_date: date
    personal_email: str | None
    personal_phone: str | None
    canonical_payload: dict[str, Any]
    source_hash: str


@dataclass(frozen=True)
class WorkflowVersion:
    workflow_version_id: str
    definition_snapshot: dict[str, Any]
    initial_tasks: tuple["InitialTask", ...]


@dataclass(frozen=True)
class InitialTask:
    task_key: str
    title: str
    task_type: str
    assigned_user_id: str | None
    assigned_group_code: str | None
    blocking: bool


@dataclass(frozen=True)
class CreateVoluntaryCaseCommand:
    organisation_id: str
    employee_id: str
    last_working_date: date
    idempotency_key: str
    request_hash: str
    case_number: str | None = None


@dataclass(frozen=True)
class CaseCreated:
    case_id: str
    case_number: str
    employee_snapshot_id: str
    workflow_instance_id: str
    task_ids: tuple[str, ...]
    audit_event_id: str
    outbox_event_ids: tuple[str, ...]
    replayed: bool = False


@dataclass(frozen=True)
class CaseSummary:
    case_id: str
    case_number: str
    organisation_id: str
    employee_id: str
    employee_display_name: str
    status: str
    row_version: int


@dataclass(frozen=True)
class ApprovalDecisionCommand:
    organisation_id: str
    approval_request_id: str
    decision: str
    reason: str | None
    expected_row_version: int
    idempotency_key: str
    request_hash: str


@dataclass(frozen=True)
class ApprovalDecided:
    approval_decision_id: str
    approval_request_id: str
    case_id: str
    task_id: str | None
    new_status: str
    audit_event_id: str
    outbox_event_ids: tuple[str, ...]
    replayed: bool = False
