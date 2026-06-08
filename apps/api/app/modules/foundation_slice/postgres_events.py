import json
from typing import Any
from uuid import uuid4

from sqlalchemy import text
from sqlalchemy.orm import Session

from app.modules.foundation_slice.domain import Principal


def insert_audit(
    session: Session,
    *,
    organisation_id: str,
    case_id: str,
    principal: Principal,
    action: str,
    resource_type: str,
    resource_id: str,
    new_state: dict[str, Any],
) -> str:
    audit_id = str(uuid4())
    session.execute(
        text(
            """
            INSERT INTO audit.audit_events
            (id, organisation_id, case_id, actor_type, actor_id, actor_role_snapshot,
             action, resource_type, resource_id, new_state, source, occurred_at)
            VALUES (:id, :organisation_id, :case_id, :actor_type, :actor_id,
                    :actor_role_snapshot, :action, :resource_type, :resource_id,
                    :new_state, 'API', now())
            """
        ),
        {
            "id": audit_id,
            "organisation_id": organisation_id,
            "case_id": case_id,
            "actor_type": principal.principal_type.value.upper(),
            "actor_id": principal.user_id,
            "actor_role_snapshot": json.dumps(sorted(principal.permissions)),
            "action": action,
            "resource_type": resource_type,
            "resource_id": resource_id,
            "new_state": json.dumps(new_state),
        },
    )
    return audit_id


def insert_outbox(
    session: Session,
    *,
    organisation_id: str,
    event_type: str,
    aggregate_type: str,
    aggregate_id: str,
    idempotency_key: str,
    payload: dict[str, Any],
) -> tuple[str, ...]:
    outbox_id = str(uuid4())
    session.execute(
        text(
            """
            INSERT INTO platform.outbox_events
            (id, organisation_id, event_type, aggregate_type, aggregate_id,
             idempotency_key, payload)
            VALUES (:id, :organisation_id, :event_type, :aggregate_type, :aggregate_id,
                    :idempotency_key, :payload)
            """
        ),
        {
            "id": outbox_id,
            "organisation_id": organisation_id,
            "event_type": event_type,
            "aggregate_type": aggregate_type,
            "aggregate_id": aggregate_id,
            "idempotency_key": idempotency_key,
            "payload": json.dumps(payload),
        },
    )
    return (outbox_id,)
