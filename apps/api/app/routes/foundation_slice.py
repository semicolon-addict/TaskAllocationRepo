import hashlib
import json
from datetime import date
from typing import Annotated

from fastapi import APIRouter, Depends, Header, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy import Engine

from app.core.request_context import request_id_var
from app.db.session import PrincipalContext, scoped_session
from app.modules.foundation_slice.domain import (
    ApprovalDecisionCommand,
    Principal,
    SliceError,
    SliceErrorCode,
)
from app.modules.foundation_slice.domain import CreateVoluntaryCaseCommand
from app.modules.foundation_slice.postgres_repository import PostgresFoundationRepository
from app.modules.foundation_slice.service import FoundationSliceService
from app.routes.health import get_engine

router = APIRouter(prefix="/api/v1", tags=["foundation-slice"])


class CreateCaseRequest(BaseModel):
    employee_id: str
    last_working_date: date
    case_number: str | None = None


class CaseCreatedResponse(BaseModel):
    case_id: str
    case_number: str
    employee_snapshot_id: str
    workflow_instance_id: str
    task_ids: tuple[str, ...]
    audit_event_id: str
    outbox_event_ids: tuple[str, ...]
    replayed: bool


class CaseResponse(BaseModel):
    case_id: str
    case_number: str
    employee_id: str
    employee_display_name: str
    status: str
    row_version: int


class ApprovalDecisionRequest(BaseModel):
    organisation_id: str
    decision: str = Field(pattern="^(APPROVED|REJECTED|RETURNED)$")
    expected_row_version: int = Field(gt=0)
    reason: str | None = None


class ApprovalDecisionResponse(BaseModel):
    approval_decision_id: str
    approval_request_id: str
    case_id: str
    task_id: str | None
    new_status: str
    audit_event_id: str
    outbox_event_ids: tuple[str, ...]
    replayed: bool


def get_current_principal() -> Principal:
    raise HTTPException(status_code=401, detail="authenticated principal is required")


def get_foundation_service(
    principal: Annotated[Principal, Depends(get_current_principal)],
    engine: Annotated[Engine, Depends(get_engine)],
):
    principal_context = PrincipalContext(
        organisation_id=principal.organisation_id,
        user_id=principal.user_id,
        principal_type=principal.principal_type.value,
        employee_id=principal.employee_id,
    )
    with scoped_session(engine, principal_context) as session:
        yield FoundationSliceService(PostgresFoundationRepository(session))


@router.post("/cases", response_model=CaseCreatedResponse, status_code=201)
def create_case(
    payload: CreateCaseRequest,
    principal: Annotated[Principal, Depends(get_current_principal)],
    service: Annotated[FoundationSliceService, Depends(get_foundation_service)],
    idempotency_key: Annotated[str, Header(alias="Idempotency-Key")],
) -> CaseCreatedResponse:
    command = CreateVoluntaryCaseCommand(
        organisation_id=principal.organisation_id,
        employee_id=payload.employee_id,
        last_working_date=payload.last_working_date,
        idempotency_key=idempotency_key,
        request_hash=_request_hash(payload),
        case_number=payload.case_number,
    )
    try:
        created = service.create_voluntary_case(principal=principal, command=command)
    except SliceError as exc:
        raise _http_error(exc) from exc
    return CaseCreatedResponse(**created.__dict__)


@router.get("/cases/{case_id}", response_model=CaseResponse)
def get_case(
    case_id: str,
    principal: Annotated[Principal, Depends(get_current_principal)],
    service: Annotated[FoundationSliceService, Depends(get_foundation_service)],
) -> CaseResponse:
    try:
        case = service.get_case(principal=principal, case_id=case_id)
    except SliceError as exc:
        raise _http_error(exc) from exc
    return CaseResponse(
        case_id=case.case_id,
        case_number=case.case_number,
        employee_id=case.employee_id,
        employee_display_name=case.employee_display_name,
        status=case.status,
        row_version=case.row_version,
    )


@router.post(
    "/approval-requests/{approval_request_id}/decisions",
    response_model=ApprovalDecisionResponse,
    status_code=201,
)
def decide_approval(
    approval_request_id: str,
    payload: ApprovalDecisionRequest,
    principal: Annotated[Principal, Depends(get_current_principal)],
    service: Annotated[FoundationSliceService, Depends(get_foundation_service)],
    idempotency_key: Annotated[str, Header(alias="Idempotency-Key")],
) -> ApprovalDecisionResponse:
    command = ApprovalDecisionCommand(
        organisation_id=payload.organisation_id,
        approval_request_id=approval_request_id,
        decision=payload.decision,
        reason=payload.reason,
        expected_row_version=payload.expected_row_version,
        idempotency_key=idempotency_key,
        request_hash=_request_hash(payload),
    )
    try:
        decided = service.decide_approval(principal=principal, command=command)
    except SliceError as exc:
        raise _http_error(exc) from exc
    return ApprovalDecisionResponse(**decided.__dict__)


def _request_hash(payload: BaseModel) -> str:
    encoded = json.dumps(payload.model_dump(mode="json"), sort_keys=True).encode()
    return hashlib.sha256(encoded).hexdigest()


def _http_error(error: SliceError) -> HTTPException:
    request_id = request_id_var.get() or "unknown"
    status = {
        SliceErrorCode.CONFLICT: 409,
        SliceErrorCode.DENIED: 404,
        SliceErrorCode.NOT_FOUND: 404,
        SliceErrorCode.VALIDATION: 422,
    }[error.code]
    return HTTPException(
        status_code=status,
        detail={
            "type": f"https://errors.closureos.example/{error.code.value.lower()}",
            "title": error.code.value.replace("_", " ").title(),
            "status": status,
            "code": error.code.value,
            "detail": str(error),
            "request_id": request_id,
            "field_errors": [],
        },
    )
