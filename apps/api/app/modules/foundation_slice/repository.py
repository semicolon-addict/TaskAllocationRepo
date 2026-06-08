from typing import Protocol

from app.modules.foundation_slice.domain import (
    ApprovalDecisionCommand,
    ApprovalDecided,
    CaseCreated,
    CaseSummary,
    CreateVoluntaryCaseCommand,
    EmployeeRecord,
    Principal,
    WorkflowVersion,
)


class FoundationRepository(Protocol):
    def load_employee_for_case(
        self,
        *,
        organisation_id: str,
        employee_id: str,
    ) -> EmployeeRecord | None: ...

    def find_published_workflow(
        self,
        *,
        organisation_id: str,
        separation_type: str,
    ) -> WorkflowVersion | None: ...

    def replay_case_create(
        self,
        *,
        organisation_id: str,
        idempotency_key: str,
        request_hash: str,
    ) -> CaseCreated | None: ...

    def create_voluntary_case_bundle(
        self,
        *,
        principal: Principal,
        command: CreateVoluntaryCaseCommand,
        employee: EmployeeRecord,
        workflow: WorkflowVersion,
    ) -> CaseCreated: ...

    def load_case_for_principal(
        self,
        *,
        principal: Principal,
        case_id: str,
    ) -> CaseSummary | None: ...

    def replay_approval_decision(
        self,
        *,
        organisation_id: str,
        idempotency_key: str,
        request_hash: str,
    ) -> ApprovalDecided | None: ...

    def decide_approval(
        self,
        *,
        principal: Principal,
        command: ApprovalDecisionCommand,
    ) -> ApprovalDecided: ...
