import json
from datetime import date
from typing import Any

from fastapi import FastAPI
from fastapi.testclient import TestClient
import pytest

from app.modules.foundation_slice.domain import (
    ApprovalDecided,
    ApprovalDecisionCommand,
    CaseCreated,
    CaseSummary,
    CreateVoluntaryCaseCommand,
    EmployeeRecord,
    Principal,
    PrincipalType,
    SliceError,
    SliceErrorCode,
    WorkflowVersion,
)
from app.modules.foundation_slice.policy import ApprovalAssignment, can_decide_approval
from app.modules.foundation_slice.postgres_events import insert_audit, insert_outbox
from app.modules.foundation_slice.postgres_repository_helpers import (
    CaseBundleIds,
    approval_decided_body,
    approval_decided_from_body,
    case_created_body,
    case_created_from_body,
    employee_from_row,
    initial_task_from_dict,
    snapshot_params,
)
from app.modules.foundation_slice.service import FoundationSliceService
from app.routes import foundation_slice


ORG_ID = "10000000-0000-0000-0000-000000000001"
USER_ID = "20000000-0000-0000-0000-000000000001"
EMPLOYEE_ID = "30000000-0000-0000-0000-000000000001"
CASE_ID = "40000000-0000-0000-0000-000000000001"


def test_case_creation_requires_internal_create_permission() -> None:
    repo = FakeRepository()
    service = FoundationSliceService(repo)
    principal = Principal(
        organisation_id=ORG_ID,
        user_id=USER_ID,
        principal_type=PrincipalType.INTERNAL,
        permissions=frozenset({"case.read"}),
    )

    with pytest.raises(SliceError) as exc:
        service.create_voluntary_case(principal=principal, command=create_case_command())

    assert exc.value.code == SliceErrorCode.DENIED
    assert repo.created_bundle is False


def test_case_creation_commits_bundle_after_employee_and_workflow_load() -> None:
    repo = FakeRepository()
    service = FoundationSliceService(repo)
    result = service.create_voluntary_case(
        principal=hr_principal(),
        command=create_case_command(),
    )

    assert result.case_id == CASE_ID
    assert repo.created_bundle is True
    assert repo.loaded_employee == EMPLOYEE_ID
    assert repo.loaded_workflow == "VOLUNTARY"


def test_case_creation_replays_completed_idempotency_key() -> None:
    repo = FakeRepository(replay_case=True)
    service = FoundationSliceService(repo)
    result = service.create_voluntary_case(
        principal=hr_principal(),
        command=create_case_command(),
    )

    assert result.replayed is True
    assert repo.created_bundle is False


def test_former_employee_can_read_only_own_case() -> None:
    repo = FakeRepository()
    service = FoundationSliceService(repo)
    former = Principal(
        organisation_id=ORG_ID,
        user_id="former-user",
        principal_type=PrincipalType.FORMER_EMPLOYEE,
        permissions=frozenset(),
        employee_id=EMPLOYEE_ID,
    )

    assert service.get_case(principal=former, case_id=CASE_ID).employee_id == EMPLOYEE_ID

    repo.case_summary = CaseSummary(
        case_id=CASE_ID,
        case_number="CSE-2026-001",
        organisation_id=ORG_ID,
        employee_id="other-employee",
        employee_display_name="Other Employee",
        status="ACTIVE",
        row_version=1,
    )
    with pytest.raises(SliceError) as exc:
        service.get_case(principal=former, case_id=CASE_ID)
    assert exc.value.code == SliceErrorCode.NOT_FOUND


def test_manager_approval_requires_permission_and_assignment() -> None:
    assignment = ApprovalAssignment(
        organisation_id=ORG_ID,
        assigned_user_id=None,
        manager_user_id=USER_ID,
        status="PENDING",
    )
    assert can_decide_approval(manager_principal(), assignment)
    assert not can_decide_approval(
        Principal(
            organisation_id=ORG_ID,
            user_id="other-manager",
            principal_type=PrincipalType.INTERNAL,
            permissions=frozenset({"approval.manager"}),
        ),
        assignment,
    )


def test_manager_decision_records_audit_and_outbox_result() -> None:
    repo = FakeRepository()
    service = FoundationSliceService(repo)

    result = service.decide_approval(
        principal=manager_principal(),
        command=approval_decision_command(),
    )

    assert result.approval_decision_id == "approval-decision-1"
    assert result.audit_event_id == "approval-audit-1"
    assert result.outbox_event_ids == ("approval-outbox-1",)
    assert repo.decided_approval is True


def test_manager_decision_replays_completed_idempotency_key() -> None:
    repo = FakeRepository(replay_approval=True)
    service = FoundationSliceService(repo)

    result = service.decide_approval(
        principal=manager_principal(),
        command=approval_decision_command(),
    )

    assert result.replayed is True
    assert repo.decided_approval is False


def test_routes_fail_closed_without_authenticated_principal() -> None:
    app = FastAPI()
    app.include_router(foundation_slice.router)
    response = TestClient(app).get(f"/api/v1/cases/{CASE_ID}")
    assert response.status_code == 401


def test_create_case_route_uses_service_and_idempotency_key() -> None:
    service = FakeRouteService()
    app = FastAPI()
    app.include_router(foundation_slice.router)
    app.dependency_overrides[foundation_slice.get_current_principal] = hr_principal
    app.dependency_overrides[foundation_slice.get_foundation_service] = lambda: service

    response = TestClient(app).post(
        "/api/v1/cases",
        headers={"Idempotency-Key": "idem-1"},
        json={"employee_id": EMPLOYEE_ID, "last_working_date": "2026-06-30"},
    )

    assert response.status_code == 201
    assert response.json()["case_id"] == CASE_ID
    assert service.last_case_command.idempotency_key == "idem-1"


def test_approval_decision_route_uses_service_and_idempotency_key() -> None:
    service = FakeRouteService()
    app = FastAPI()
    app.include_router(foundation_slice.router)
    app.dependency_overrides[foundation_slice.get_current_principal] = manager_principal
    app.dependency_overrides[foundation_slice.get_foundation_service] = lambda: service

    response = TestClient(app).post(
        "/api/v1/approval-requests/approval-request-1/decisions",
        headers={"Idempotency-Key": "approval-idem-1"},
        json={"organisation_id": ORG_ID, "decision": "APPROVED", "expected_row_version": 1},
    )

    assert response.status_code == 201
    assert response.json()["approval_decision_id"] == "approval-decision-1"
    assert service.last_approval_command.idempotency_key == "approval-idem-1"


def test_postgres_event_helpers_serialize_audit_and_outbox_payloads() -> None:
    session = CaptureSession()

    audit_id = insert_audit(
        session,
        organisation_id=ORG_ID,
        case_id=CASE_ID,
        principal=hr_principal(),
        action="CASE_CREATED",
        resource_type="separation_case",
        resource_id=CASE_ID,
        new_state={"status": "ACTIVE"},
    )
    outbox_ids = insert_outbox(
        session,
        organisation_id=ORG_ID,
        event_type="case.created",
        aggregate_type="separation_case",
        aggregate_id=CASE_ID,
        idempotency_key="case-created-1",
        payload={"case_id": CASE_ID},
    )

    audit_params = session.executions[0]["params"]
    outbox_params = session.executions[1]["params"]
    assert audit_id == audit_params["id"]
    assert audit_params["actor_type"] == "INTERNAL"
    assert json.loads(audit_params["actor_role_snapshot"]) == ["case.create", "case.read"]
    assert json.loads(audit_params["new_state"]) == {"status": "ACTIVE"}
    assert outbox_ids == (outbox_params["id"],)
    assert json.loads(outbox_params["payload"]) == {"case_id": CASE_ID}


def test_postgres_repository_helpers_build_and_round_trip_payloads() -> None:
    record = employee_from_row(
        {
            "id": EMPLOYEE_ID,
            "organisation_id": ORG_ID,
            "employee_number": "EMP-A-001",
            "full_name": "Former Employee A",
            "designation": "Engineer",
            "employment_type": "FULL_TIME",
            "legal_entity_id": "legal-entity-1",
            "department_id": None,
            "location_id": "location-1",
            "manager_employee_id": None,
            "manager_user_id": USER_ID,
            "joining_date": date(2024, 1, 1),
            "personal_email": "former.a@example.test",
            "personal_phone": None,
        }
    )
    task = initial_task_from_dict(
        {
            "task_key": "employee-submit",
            "title": "Submit acknowledgement",
            "task_type": "EMPLOYEE_SUBMISSION",
        }
    )
    params = snapshot_params("snapshot-1", hr_principal(), record)
    ids = CaseBundleIds.create()

    created_body = case_created_body(created_case())
    decided_body = approval_decided_body(approval_decided())

    assert record.department_id is None
    assert record.manager_user_id == USER_ID
    assert len(record.source_hash) == 64
    assert task.blocking is True
    assert params["captured_by"] == USER_ID
    assert json.loads(params["canonical_payload"])["joining_date"] == "2024-01-01"
    assert len(ids.case_id) == 36
    assert case_created_from_body(created_body, replayed=True).replayed is True
    assert approval_decided_from_body(decided_body, replayed=True).replayed is True


def create_case_command() -> CreateVoluntaryCaseCommand:
    return CreateVoluntaryCaseCommand(
        organisation_id=ORG_ID,
        employee_id=EMPLOYEE_ID,
        last_working_date=date(2026, 6, 30),
        idempotency_key="idem-1",
        request_hash="a" * 64,
    )


def approval_decision_command() -> ApprovalDecisionCommand:
    return ApprovalDecisionCommand(
        organisation_id=ORG_ID,
        approval_request_id="approval-request-1",
        decision="APPROVED",
        reason=None,
        expected_row_version=1,
        idempotency_key="approval-idem-1",
        request_hash="b" * 64,
    )


def hr_principal() -> Principal:
    return Principal(
        organisation_id=ORG_ID,
        user_id=USER_ID,
        principal_type=PrincipalType.INTERNAL,
        permissions=frozenset({"case.create", "case.read"}),
    )


def manager_principal() -> Principal:
    return Principal(
        organisation_id=ORG_ID,
        user_id=USER_ID,
        principal_type=PrincipalType.INTERNAL,
        permissions=frozenset({"approval.manager"}),
    )


def employee_record() -> EmployeeRecord:
    return EmployeeRecord(
        employee_id=EMPLOYEE_ID,
        organisation_id=ORG_ID,
        employee_number="EMP-A-001",
        full_name="Former Employee A",
        designation="Engineer",
        employment_type="FULL_TIME",
        legal_entity_id="11000000-0000-0000-0000-000000000001",
        department_id=None,
        location_id=None,
        manager_employee_id=None,
        manager_user_id=None,
        joining_date=date(2024, 1, 1),
        personal_email="former.a@example.test",
        personal_phone=None,
        canonical_payload={"employee_number": "EMP-A-001"},
        source_hash="a" * 64,
    )


def created_case(*, replayed: bool = False) -> CaseCreated:
    return CaseCreated(
        case_id=CASE_ID,
        case_number="CSE-2026-001",
        employee_snapshot_id="31000000-0000-0000-0000-000000000001",
        workflow_instance_id="50000000-0000-0000-0000-000000000001",
        task_ids=("60000000-0000-0000-0000-000000000001",),
        audit_event_id="70000000-0000-0000-0000-000000000001",
        outbox_event_ids=("80000000-0000-0000-0000-000000000001",),
        replayed=replayed,
    )


def approval_decided(*, replayed: bool = False) -> ApprovalDecided:
    return ApprovalDecided(
        approval_decision_id="approval-decision-1",
        approval_request_id="approval-request-1",
        case_id=CASE_ID,
        task_id="task-1",
        new_status="APPROVED",
        audit_event_id="approval-audit-1",
        outbox_event_ids=("approval-outbox-1",),
        replayed=replayed,
    )


class FakeRepository:
    def __init__(self, *, replay_case: bool = False, replay_approval: bool = False) -> None:
        self.replay_case = replay_case
        self.replay_approval = replay_approval
        self.created_bundle = False
        self.decided_approval = False
        self.loaded_employee: str | None = None
        self.loaded_workflow: str | None = None
        self.case_summary = CaseSummary(
            case_id=CASE_ID,
            case_number="CSE-2026-001",
            organisation_id=ORG_ID,
            employee_id=EMPLOYEE_ID,
            employee_display_name="Former Employee A",
            status="ACTIVE",
            row_version=1,
        )

    def replay_case_create(self, **kwargs: Any) -> CaseCreated | None:
        return created_case(replayed=True) if self.replay_case else None

    def load_employee_for_case(self, *, organisation_id: str, employee_id: str) -> EmployeeRecord:
        self.loaded_employee = employee_id
        return employee_record()

    def find_published_workflow(self, *, organisation_id: str, separation_type: str) -> WorkflowVersion:
        self.loaded_workflow = separation_type
        return WorkflowVersion("workflow-version", {"tasks": []}, ())

    def create_voluntary_case_bundle(self, **kwargs: Any) -> CaseCreated:
        self.created_bundle = True
        return created_case()

    def load_case_for_principal(self, **kwargs: Any) -> CaseSummary:
        return self.case_summary

    def replay_approval_decision(self, **kwargs: Any) -> ApprovalDecided | None:
        return approval_decided(replayed=True) if self.replay_approval else None

    def decide_approval(self, **kwargs: Any) -> ApprovalDecided:
        self.decided_approval = True
        return approval_decided()


class FakeRouteService:
    def __init__(self) -> None:
        self.last_case_command = create_case_command()
        self.last_approval_command = approval_decision_command()

    def create_voluntary_case(
        self,
        *,
        principal: Principal,
        command: CreateVoluntaryCaseCommand,
    ) -> CaseCreated:
        self.last_case_command = command
        return created_case()

    def decide_approval(
        self,
        *,
        principal: Principal,
        command: ApprovalDecisionCommand,
    ) -> ApprovalDecided:
        self.last_approval_command = command
        return approval_decided()


class CaptureSession:
    def __init__(self) -> None:
        self.executions: list[dict[str, Any]] = []

    def execute(self, statement: object, params: dict[str, Any]) -> None:
        self.executions.append({"statement": statement, "params": params})
