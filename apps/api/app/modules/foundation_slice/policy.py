from dataclasses import dataclass

from app.modules.foundation_slice.domain import (
    CaseSummary,
    Principal,
    PrincipalType,
)


@dataclass(frozen=True)
class ApprovalAssignment:
    organisation_id: str
    assigned_user_id: str | None
    manager_user_id: str | None
    status: str


def can_create_voluntary_case(principal: Principal, organisation_id: str) -> bool:
    return (
        principal.organisation_id == organisation_id
        and principal.principal_type == PrincipalType.INTERNAL
        and principal.has_permission("case.create")
    )


def can_read_case(principal: Principal, case: CaseSummary) -> bool:
    if principal.organisation_id != case.organisation_id:
        return False
    if principal.principal_type == PrincipalType.FORMER_EMPLOYEE:
        return principal.employee_id == case.employee_id
    return principal.principal_type == PrincipalType.INTERNAL and principal.has_permission("case.read")


def can_decide_approval(principal: Principal, assignment: ApprovalAssignment) -> bool:
    if principal.organisation_id != assignment.organisation_id:
        return False
    if principal.principal_type != PrincipalType.INTERNAL:
        return False
    if not principal.has_permission("approval.manager"):
        return False
    return principal.user_id in {assignment.assigned_user_id, assignment.manager_user_id}
