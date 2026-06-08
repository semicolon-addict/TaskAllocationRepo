import json
from datetime import UTC, datetime, timedelta
from typing import Any
from uuid import uuid4

from sqlalchemy import RowMapping, text
from sqlalchemy.orm import Session

from app.modules.foundation_slice.domain import (
    ApprovalDecisionCommand,
    ApprovalDecided,
    CaseCreated,
    CaseSummary,
    CreateVoluntaryCaseCommand,
    EmployeeRecord,
    Principal,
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
    optional_str,
    snapshot_params,
)


class PostgresFoundationRepository:
    def __init__(self, session: Session) -> None:
        self.session = session

    def load_employee_for_case(
        self,
        *,
        organisation_id: str,
        employee_id: str,
    ) -> EmployeeRecord | None:
        row = self.session.execute(
            text(
                """
                SELECT e.id, e.organisation_id, e.employee_number, e.full_name,
                       e.legal_entity_id, e.department_id, e.location_id,
                       e.manager_employee_id, e.personal_email, e.personal_phone,
                       er.designation, er.employment_type, er.joining_date,
                       manager.linked_user_id AS manager_user_id
                FROM employee.employees e
                JOIN employee.employment_records er ON er.employee_id = e.id
                LEFT JOIN employee.employees manager ON manager.id = e.manager_employee_id
                WHERE e.id = :employee_id
                  AND e.organisation_id = :organisation_id
                  AND e.status IN ('ACTIVE','NOTICE','EXITED')
                  AND (er.valid_to IS NULL OR er.valid_to >= CURRENT_DATE)
                ORDER BY er.valid_from DESC
                LIMIT 1
                """
            ),
            {"employee_id": employee_id, "organisation_id": organisation_id},
        ).mappings().first()
        return employee_from_row(row) if row is not None else None

    def find_published_workflow(
        self,
        *,
        organisation_id: str,
        separation_type: str,
    ) -> WorkflowVersion | None:
        definition_code = f"{separation_type}_SEPARATION"
        version = self.session.execute(
            text(
                """
                SELECT wv.id, wv.definition
                FROM workflow.workflow_versions wv
                JOIN workflow.workflow_definitions wd ON wd.id = wv.workflow_definition_id
                WHERE wv.organisation_id = :organisation_id
                  AND wd.code = :definition_code
                  AND wd.active = true
                  AND wv.status = 'PUBLISHED'
                ORDER BY wv.version_number DESC
                LIMIT 1
                """
            ),
            {"organisation_id": organisation_id, "definition_code": definition_code},
        ).mappings().first()
        if version is None:
            return None
        tasks = tuple(initial_task_from_dict(item) for item in version["definition"].get("tasks", []))
        return WorkflowVersion(str(version["id"]), dict(version["definition"]), tasks)

    def replay_case_create(
        self,
        *,
        organisation_id: str,
        idempotency_key: str,
        request_hash: str,
    ) -> CaseCreated | None:
        body = self._completed_idempotency_body(
            organisation_id=organisation_id,
            operation="case.create.voluntary",
            idempotency_key=idempotency_key,
            request_hash=request_hash,
        )
        return case_created_from_body(body, replayed=True) if body is not None else None

    def create_voluntary_case_bundle(
        self,
        *,
        principal: Principal,
        command: CreateVoluntaryCaseCommand,
        employee: EmployeeRecord,
        workflow: WorkflowVersion,
    ) -> CaseCreated:
        ids = CaseBundleIds.create()
        self._insert_case_idempotency(command)
        self._insert_snapshot(ids, principal, employee)
        case_number = command.case_number or f"SEP-{ids.case_id[:8].upper()}"
        self._insert_case(ids, principal, command, employee, case_number)
        self._insert_workflow(ids, command, workflow)
        task_ids = self._insert_initial_tasks(ids, command, workflow)
        audit_id = insert_audit(
            self.session,
            organisation_id=command.organisation_id,
            case_id=ids.case_id,
            principal=principal,
            action="CASE_CREATED",
            resource_type="separation_case",
            resource_id=ids.case_id,
            new_state={"status": "ACTIVE", "case_number": case_number},
        )
        outbox_ids = insert_outbox(
            self.session,
            organisation_id=command.organisation_id,
            event_type="case.created",
            aggregate_type="separation_case",
            aggregate_id=ids.case_id,
            idempotency_key=f"case:{ids.case_id}:created",
            payload={"case_id": ids.case_id, "case_number": case_number},
        )
        created = CaseCreated(
            case_id=ids.case_id,
            case_number=case_number,
            employee_snapshot_id=ids.snapshot_id,
            workflow_instance_id=ids.workflow_instance_id,
            task_ids=task_ids,
            audit_event_id=audit_id,
            outbox_event_ids=outbox_ids,
        )
        self._complete_idempotency(
            operation="case.create.voluntary",
            organisation_id=command.organisation_id,
            idempotency_key=command.idempotency_key,
            response_body=case_created_body(created),
        )
        return created

    def load_case_for_principal(
        self,
        *,
        principal: Principal,
        case_id: str,
    ) -> CaseSummary | None:
        row = self.session.execute(
            text(
                """
                SELECT c.id, c.case_number, c.organisation_id, c.employee_id,
                       s.full_name AS employee_display_name, c.status, c.row_version
                FROM case_mgmt.separation_cases c
                JOIN case_mgmt.employment_snapshots s ON s.id = c.employment_snapshot_id
                WHERE c.id = :case_id
                  AND c.organisation_id = :organisation_id
                """
            ),
            {"case_id": case_id, "organisation_id": principal.organisation_id},
        ).mappings().first()
        if row is None:
            return None
        return CaseSummary(
            case_id=str(row["id"]),
            case_number=str(row["case_number"]),
            organisation_id=str(row["organisation_id"]),
            employee_id=str(row["employee_id"]),
            employee_display_name=str(row["employee_display_name"]),
            status=str(row["status"]),
            row_version=int(row["row_version"]),
        )

    def replay_approval_decision(
        self,
        *,
        organisation_id: str,
        idempotency_key: str,
        request_hash: str,
    ) -> ApprovalDecided | None:
        body = self._completed_idempotency_body(
            organisation_id=organisation_id,
            operation="approval.decide",
            idempotency_key=idempotency_key,
            request_hash=request_hash,
        )
        return approval_decided_from_body(body, replayed=True) if body is not None else None

    def decide_approval(
        self,
        *,
        principal: Principal,
        command: ApprovalDecisionCommand,
    ) -> ApprovalDecided:
        row = self._load_approval_for_update(command)
        assignment = ApprovalAssignment(
            organisation_id=str(row["organisation_id"]),
            assigned_user_id=optional_str(row["assigned_user_id"]),
            manager_user_id=optional_str(row["manager_user_id"]),
            status=str(row["status"]),
        )
        if not can_decide_approval(principal, assignment):
            raise SliceError(SliceErrorCode.DENIED, "approval decision is not authorised")
        if int(row["row_version"]) != command.expected_row_version:
            raise SliceError(SliceErrorCode.CONFLICT, "approval request version changed")
        if row["status"] != "PENDING":
            raise SliceError(SliceErrorCode.CONFLICT, "approval request is not pending")

        self._insert_approval_idempotency(command)
        decision_id = str(uuid4())
        self.session.execute(
            text(
                """
                INSERT INTO approval.approval_decisions
                (id, organisation_id, approval_request_id, decision, reason, decided_by,
                 idempotency_key)
                VALUES (:id, :organisation_id, :approval_request_id, :decision, :reason,
                        :decided_by, :idempotency_key)
                """
            ),
            {
                "id": decision_id,
                "organisation_id": command.organisation_id,
                "approval_request_id": command.approval_request_id,
                "decision": command.decision,
                "reason": command.reason,
                "decided_by": principal.user_id,
                "idempotency_key": command.idempotency_key,
            },
        )
        self._advance_approval_state(command, row)
        audit_id = insert_audit(
            self.session,
            organisation_id=command.organisation_id,
            case_id=str(row["case_id"]),
            principal=principal,
            action="APPROVAL_DECIDED",
            resource_type="approval_request",
            resource_id=command.approval_request_id,
            new_state={"decision": command.decision},
        )
        outbox_ids = insert_outbox(
            self.session,
            organisation_id=command.organisation_id,
            event_type="approval.decided",
            aggregate_type="approval_request",
            aggregate_id=command.approval_request_id,
            idempotency_key=f"approval:{decision_id}:decided",
            payload={"approval_request_id": command.approval_request_id, "decision": command.decision},
        )
        decided = ApprovalDecided(
            approval_decision_id=decision_id,
            approval_request_id=command.approval_request_id,
            case_id=str(row["case_id"]),
            task_id=optional_str(row["task_id"]),
            new_status=command.decision,
            audit_event_id=audit_id,
            outbox_event_ids=outbox_ids,
        )
        self._complete_idempotency(
            operation="approval.decide",
            organisation_id=command.organisation_id,
            idempotency_key=command.idempotency_key,
            response_body=approval_decided_body(decided),
        )
        return decided

    def _completed_idempotency_body(
        self,
        *,
        organisation_id: str,
        operation: str,
        idempotency_key: str,
        request_hash: str,
    ) -> dict[str, Any] | None:
        row = self.session.execute(
            text(
                """
                SELECT request_hash, status, response_body
                FROM platform.idempotency_keys
                WHERE organisation_id = :organisation_id
                  AND operation = :operation
                  AND idempotency_key = :idempotency_key
                """
            ),
            {
                "organisation_id": organisation_id,
                "operation": operation,
                "idempotency_key": idempotency_key,
            },
        ).mappings().first()
        if row is None:
            return None
        if row["request_hash"] != request_hash:
            raise SliceError(SliceErrorCode.CONFLICT, "idempotency key was used for another request")
        if row["status"] != "COMPLETED":
            raise SliceError(SliceErrorCode.CONFLICT, "matching request is still in progress")
        return dict(row["response_body"])

    def _insert_case_idempotency(self, command: CreateVoluntaryCaseCommand) -> None:
        self._insert_idempotency(
            operation="case.create.voluntary",
            organisation_id=command.organisation_id,
            idempotency_key=command.idempotency_key,
            request_hash=command.request_hash,
        )

    def _insert_approval_idempotency(self, command: ApprovalDecisionCommand) -> None:
        self._insert_idempotency(
            operation="approval.decide",
            organisation_id=command.organisation_id,
            idempotency_key=command.idempotency_key,
            request_hash=command.request_hash,
        )

    def _insert_idempotency(
        self,
        *,
        operation: str,
        organisation_id: str,
        idempotency_key: str,
        request_hash: str,
    ) -> None:
        self.session.execute(
            text(
                """
                INSERT INTO platform.idempotency_keys
                (organisation_id, operation, idempotency_key, request_hash, expires_at)
                VALUES (:organisation_id, :operation, :idempotency_key, :request_hash, :expires_at)
                """
            ),
            {
                "organisation_id": organisation_id,
                "operation": operation,
                "idempotency_key": idempotency_key,
                "request_hash": request_hash,
                "expires_at": datetime.now(UTC) + timedelta(days=7),
            },
        )

    def _complete_idempotency(
        self,
        *,
        operation: str,
        organisation_id: str,
        idempotency_key: str,
        response_body: dict[str, Any],
    ) -> None:
        self.session.execute(
            text(
                """
                UPDATE platform.idempotency_keys
                SET status = 'COMPLETED', response_status = 201,
                    response_body = :response_body, completed_at = now()
                WHERE organisation_id = :organisation_id
                  AND operation = :operation
                  AND idempotency_key = :idempotency_key
                """
            ),
            {
                "organisation_id": organisation_id,
                "operation": operation,
                "idempotency_key": idempotency_key,
                "response_body": json.dumps(response_body),
            },
        )

    def _insert_snapshot(
        self,
        ids: CaseBundleIds,
        principal: Principal,
        employee: EmployeeRecord,
    ) -> None:
        self.session.execute(
            text(
                """
                INSERT INTO case_mgmt.employment_snapshots
                (id, organisation_id, employee_id, employee_number, full_name, designation,
                 employment_type, legal_entity_id, department_id, location_id, manager_employee_id,
                 joining_date, personal_email, personal_phone, canonical_payload, source_hash,
                 captured_from, captured_by)
                VALUES (:id, :organisation_id, :employee_id, :employee_number, :full_name,
                        :designation, :employment_type, :legal_entity_id, :department_id,
                        :location_id, :manager_employee_id, :joining_date, :personal_email,
                        :personal_phone, :canonical_payload, :source_hash, 'CASE_CREATE',
                        :captured_by)
                """
            ),
            snapshot_params(ids.snapshot_id, principal, employee),
        )

    def _insert_case(
        self,
        ids: CaseBundleIds,
        principal: Principal,
        command: CreateVoluntaryCaseCommand,
        employee: EmployeeRecord,
        case_number: str,
    ) -> None:
        self.session.execute(
            text(
                """
                INSERT INTO case_mgmt.separation_cases
                (id, organisation_id, case_number, employee_id, employment_snapshot_id,
                 separation_type, last_working_date, status, classification, case_owner_user_id,
                 opened_at, created_by)
                VALUES (:id, :organisation_id, :case_number, :employee_id, :snapshot_id,
                        'VOLUNTARY', :last_working_date, 'ACTIVE', 'CONFIDENTIAL',
                        :case_owner_user_id, now(), :created_by)
                """
            ),
            {
                "id": ids.case_id,
                "organisation_id": command.organisation_id,
                "case_number": case_number,
                "employee_id": employee.employee_id,
                "snapshot_id": ids.snapshot_id,
                "last_working_date": command.last_working_date,
                "case_owner_user_id": principal.user_id,
                "created_by": principal.user_id,
            },
        )

    def _insert_workflow(
        self,
        ids: CaseBundleIds,
        command: CreateVoluntaryCaseCommand,
        workflow: WorkflowVersion,
    ) -> None:
        self.session.execute(
            text(
                """
                INSERT INTO workflow.workflow_instances
                (id, organisation_id, case_id, workflow_version_id, status, definition_snapshot)
                VALUES (:id, :organisation_id, :case_id, :workflow_version_id, 'ACTIVE',
                        :definition_snapshot)
                """
            ),
            {
                "id": ids.workflow_instance_id,
                "organisation_id": command.organisation_id,
                "case_id": ids.case_id,
                "workflow_version_id": workflow.workflow_version_id,
                "definition_snapshot": json.dumps(workflow.definition_snapshot),
            },
        )

    def _insert_initial_tasks(
        self,
        ids: CaseBundleIds,
        command: CreateVoluntaryCaseCommand,
        workflow: WorkflowVersion,
    ) -> tuple[str, ...]:
        task_ids = []
        for task in workflow.initial_tasks:
            task_id = str(uuid4())
            task_ids.append(task_id)
            self.session.execute(
                text(
                    """
                    INSERT INTO workflow.task_instances
                    (id, organisation_id, case_id, workflow_instance_id, task_key, task_type,
                     title, status, assigned_group_code, assigned_user_id, blocking, activated_at)
                    VALUES (:id, :organisation_id, :case_id, :workflow_instance_id, :task_key,
                            :task_type, :title, 'READY', :assigned_group_code, :assigned_user_id,
                            :blocking, now())
                    """
                ),
                {
                    "id": task_id,
                    "organisation_id": command.organisation_id,
                    "case_id": ids.case_id,
                    "workflow_instance_id": ids.workflow_instance_id,
                    "task_key": task.task_key,
                    "task_type": task.task_type,
                    "title": task.title,
                    "assigned_group_code": task.assigned_group_code,
                    "assigned_user_id": task.assigned_user_id,
                    "blocking": task.blocking,
                },
            )
        return tuple(task_ids)

    def _load_approval_for_update(self, command: ApprovalDecisionCommand) -> RowMapping:
        row = self.session.execute(
            text(
                """
                SELECT ar.id, ar.organisation_id, ar.case_id, ar.task_id, ar.status,
                       ar.row_version, ti.assigned_user_id, manager.linked_user_id AS manager_user_id
                FROM approval.approval_requests ar
                JOIN case_mgmt.separation_cases c ON c.id = ar.case_id
                LEFT JOIN workflow.task_instances ti ON ti.id = ar.task_id
                LEFT JOIN employee.employees e ON e.id = c.employee_id
                LEFT JOIN employee.employees manager ON manager.id = e.manager_employee_id
                WHERE ar.id = :approval_request_id
                  AND ar.organisation_id = :organisation_id
                FOR UPDATE
                """
            ),
            {
                "approval_request_id": command.approval_request_id,
                "organisation_id": command.organisation_id,
            },
        ).mappings().first()
        if row is None:
            raise SliceError(SliceErrorCode.NOT_FOUND, "approval request is unavailable")
        return row

    def _advance_approval_state(self, command: ApprovalDecisionCommand, row: RowMapping) -> None:
        self.session.execute(
            text(
                """
                UPDATE approval.approval_requests
                SET status = :status, row_version = row_version + 1
                WHERE id = :approval_request_id
                """
            ),
            {"status": command.decision, "approval_request_id": command.approval_request_id},
        )
        if row["task_id"] is not None:
            self.session.execute(
                text(
                    """
                    UPDATE workflow.task_instances
                    SET status = :status, row_version = row_version + 1, completed_at = now()
                    WHERE id = :task_id
                    """
                ),
                {"status": command.decision, "task_id": row["task_id"]},
            )
