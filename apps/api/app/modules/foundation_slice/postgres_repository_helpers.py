import hashlib
import json
from typing import Any
from uuid import uuid4

from sqlalchemy import RowMapping

from app.modules.foundation_slice.domain import (
    ApprovalDecided,
    CaseCreated,
    EmployeeRecord,
    InitialTask,
    Principal,
)


class CaseBundleIds:
    def __init__(self, case_id: str, snapshot_id: str, workflow_instance_id: str) -> None:
        self.case_id = case_id
        self.snapshot_id = snapshot_id
        self.workflow_instance_id = workflow_instance_id

    @classmethod
    def create(cls) -> "CaseBundleIds":
        return cls(str(uuid4()), str(uuid4()), str(uuid4()))


def employee_from_row(row: RowMapping) -> EmployeeRecord:
    canonical = {
        "employee_number": str(row["employee_number"]),
        "full_name": str(row["full_name"]),
        "designation": str(row["designation"]),
        "employment_type": str(row["employment_type"]),
        "joining_date": row["joining_date"].isoformat(),
    }
    source_hash = hashlib.sha256(json.dumps(canonical, sort_keys=True).encode()).hexdigest()
    return EmployeeRecord(
        employee_id=str(row["id"]),
        organisation_id=str(row["organisation_id"]),
        employee_number=str(row["employee_number"]),
        full_name=str(row["full_name"]),
        designation=str(row["designation"]),
        employment_type=str(row["employment_type"]),
        legal_entity_id=str(row["legal_entity_id"]),
        department_id=optional_str(row["department_id"]),
        location_id=optional_str(row["location_id"]),
        manager_employee_id=optional_str(row["manager_employee_id"]),
        manager_user_id=optional_str(row["manager_user_id"]),
        joining_date=row["joining_date"],
        personal_email=optional_str(row["personal_email"]),
        personal_phone=optional_str(row["personal_phone"]),
        canonical_payload=canonical,
        source_hash=source_hash,
    )


def initial_task_from_dict(item: dict[str, Any]) -> InitialTask:
    return InitialTask(
        task_key=str(item["task_key"]),
        title=str(item["title"]),
        task_type=str(item["task_type"]),
        assigned_user_id=item.get("assigned_user_id"),
        assigned_group_code=item.get("assigned_group_code"),
        blocking=bool(item.get("blocking", True)),
    )


def snapshot_params(snapshot_id: str, principal: Principal, employee: EmployeeRecord) -> dict[str, Any]:
    return {
        "id": snapshot_id,
        "organisation_id": employee.organisation_id,
        "employee_id": employee.employee_id,
        "employee_number": employee.employee_number,
        "full_name": employee.full_name,
        "designation": employee.designation,
        "employment_type": employee.employment_type,
        "legal_entity_id": employee.legal_entity_id,
        "department_id": employee.department_id,
        "location_id": employee.location_id,
        "manager_employee_id": employee.manager_employee_id,
        "joining_date": employee.joining_date,
        "personal_email": employee.personal_email,
        "personal_phone": employee.personal_phone,
        "canonical_payload": json.dumps(employee.canonical_payload),
        "source_hash": employee.source_hash,
        "captured_by": principal.user_id,
    }


def case_created_body(created: CaseCreated) -> dict[str, Any]:
    return {
        "case_id": created.case_id,
        "case_number": created.case_number,
        "employee_snapshot_id": created.employee_snapshot_id,
        "workflow_instance_id": created.workflow_instance_id,
        "task_ids": list(created.task_ids),
        "audit_event_id": created.audit_event_id,
        "outbox_event_ids": list(created.outbox_event_ids),
    }


def case_created_from_body(body: dict[str, Any], *, replayed: bool) -> CaseCreated:
    return CaseCreated(
        case_id=str(body["case_id"]),
        case_number=str(body["case_number"]),
        employee_snapshot_id=str(body["employee_snapshot_id"]),
        workflow_instance_id=str(body["workflow_instance_id"]),
        task_ids=tuple(body["task_ids"]),
        audit_event_id=str(body["audit_event_id"]),
        outbox_event_ids=tuple(body["outbox_event_ids"]),
        replayed=replayed,
    )


def approval_decided_body(decided: ApprovalDecided) -> dict[str, Any]:
    return {
        "approval_decision_id": decided.approval_decision_id,
        "approval_request_id": decided.approval_request_id,
        "case_id": decided.case_id,
        "task_id": decided.task_id,
        "new_status": decided.new_status,
        "audit_event_id": decided.audit_event_id,
        "outbox_event_ids": list(decided.outbox_event_ids),
    }


def approval_decided_from_body(body: dict[str, Any], *, replayed: bool) -> ApprovalDecided:
    return ApprovalDecided(
        approval_decision_id=str(body["approval_decision_id"]),
        approval_request_id=str(body["approval_request_id"]),
        case_id=str(body["case_id"]),
        task_id=body["task_id"],
        new_status=str(body["new_status"]),
        audit_event_id=str(body["audit_event_id"]),
        outbox_event_ids=tuple(body["outbox_event_ids"]),
        replayed=replayed,
    )


def optional_str(value: object) -> str | None:
    return None if value is None else str(value)
