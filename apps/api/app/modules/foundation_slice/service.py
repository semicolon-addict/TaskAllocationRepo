from app.modules.foundation_slice.domain import (
    ApprovalDecisionCommand,
    ApprovalDecided,
    CaseCreated,
    CaseSummary,
    CreateVoluntaryCaseCommand,
    Principal,
    SliceError,
    SliceErrorCode,
)
from app.modules.foundation_slice.policy import can_create_voluntary_case, can_read_case
from app.modules.foundation_slice.repository import FoundationRepository


class FoundationSliceService:
    def __init__(self, repository: FoundationRepository) -> None:
        self.repository = repository

    def create_voluntary_case(
        self,
        *,
        principal: Principal,
        command: CreateVoluntaryCaseCommand,
    ) -> CaseCreated:
        if not can_create_voluntary_case(principal, command.organisation_id):
            raise SliceError(SliceErrorCode.DENIED, "case creation is not authorised")

        replay = self.repository.replay_case_create(
            organisation_id=command.organisation_id,
            idempotency_key=command.idempotency_key,
            request_hash=command.request_hash,
        )
        if replay is not None:
            return replay

        employee = self.repository.load_employee_for_case(
            organisation_id=command.organisation_id,
            employee_id=command.employee_id,
        )
        if employee is None:
            raise SliceError(SliceErrorCode.NOT_FOUND, "employee is unavailable")

        workflow = self.repository.find_published_workflow(
            organisation_id=command.organisation_id,
            separation_type="VOLUNTARY",
        )
        if workflow is None:
            raise SliceError(SliceErrorCode.CONFLICT, "no published workflow version is available")

        return self.repository.create_voluntary_case_bundle(
            principal=principal,
            command=command,
            employee=employee,
            workflow=workflow,
        )

    def get_case(self, *, principal: Principal, case_id: str) -> CaseSummary:
        case = self.repository.load_case_for_principal(principal=principal, case_id=case_id)
        if case is None or not can_read_case(principal, case):
            raise SliceError(SliceErrorCode.NOT_FOUND, "case is unavailable")
        return case

    def decide_approval(
        self,
        *,
        principal: Principal,
        command: ApprovalDecisionCommand,
    ) -> ApprovalDecided:
        if command.decision not in {"APPROVED", "REJECTED", "RETURNED"}:
            raise SliceError(SliceErrorCode.VALIDATION, "unsupported approval decision")

        replay = self.repository.replay_approval_decision(
            organisation_id=command.organisation_id,
            idempotency_key=command.idempotency_key,
            request_hash=command.request_hash,
        )
        if replay is not None:
            return replay

        return self.repository.decide_approval(principal=principal, command=command)
