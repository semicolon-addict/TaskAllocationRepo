from dataclasses import dataclass
from typing import Any

from app.job_types import JobType


@dataclass(frozen=True)
class JobSpecification:
    job_type: JobType
    trigger: str
    payload_required: tuple[str, ...]
    max_attempts: int
    backoff: str
    compensation: str
    idempotency_key: str


JOB_CATALOG: dict[JobType, JobSpecification] = {
    JobType.GENERATE_DOCUMENT: JobSpecification(
        job_type=JobType.GENERATE_DOCUMENT,
        trigger="HR-approved document request and all required source fields frozen",
        payload_required=("organisation_id","case_id","document_id","document_version_id",
                          "template_version_id","generation_input_hash"),
        max_attempts=5,
        backoff="5s, 15s, 45s, 135s, 405s with deterministic ±20% jitter",
        compensation="Mark version FAILED; retain prior released version; enqueue orphan cleanup for "
                     "temporary objects; do not expose draft.",
        idempotency_key="document-version:{document_version_id}:generate:{generation_input_hash}",
    ),
    JobType.ENCRYPT_PDF: JobSpecification(
        job_type=JobType.ENCRYPT_PDF,
        trigger="Released master exists and an authorised protected-copy request is approved",
        payload_required=("organisation_id","case_id","document_version_id","copy_id",
                          "recipient_user_id","master_sha256","watermark_profile"),
        max_attempts=5,
        backoff="5s, 15s, 45s, 135s, 405s with deterministic ±20% jitter",
        compensation="Delete/tag any temporary protected object, revoke secret reference, keep master "
                     "unchanged, record denied/unavailable copy event.",
        idempotency_key="document-copy:{copy_id}:protect:{master_sha256}",
    ),
    JobType.SEND_NOTIFICATION: JobSpecification(
        job_type=JobType.SEND_NOTIFICATION,
        trigger="A notifications_outbox row becomes available after business commit",
        payload_required=("organisation_id","notification_outbox_id","channel","template_code",
                          "template_version","recipient_reference"),
        max_attempts=8,
        backoff="10s exponential x2 capped at 30m; honour Retry-After",
        compensation="No business rollback. Mark failed/dead-letter, expose operator retry and use "
                     "alternate approved channel only through a new outbox record.",
        idempotency_key="notification:{notification_outbox_id}:{channel}",
    ),
    JobType.CREATE_COURIER_ORDER: JobSpecification(
        job_type=JobType.CREATE_COURIER_ORDER,
        trigger="Delivery order READY with verified address and approved document package",
        payload_required=("organisation_id","delivery_order_id","shipment_id","provider_code",
                          "merchant_reference","package_hash"),
        max_attempts=6,
        backoff="5s, 20s, 60s, 180s, 600s, 1800s with provider Retry-After",
        compensation="Query provider by merchant reference before retry. If remote order exists, "
                     "adopt it. If local commit fails after creation, reconciliation links it. "
                     "If business cancellation follows, enqueue cancel order.",
        idempotency_key="courier:{provider_code}:{delivery_order_id}:{package_hash}",
    ),
    JobType.RECONCILE_WEBHOOK: JobSpecification(
        job_type=JobType.RECONCILE_WEBHOOK,
        trigger="Webhook inbox row RECEIVED/FAILED or scheduled stale-shipment reconciliation",
        payload_required=("provider_code","webhook_inbox_id","payload_hash"),
        max_attempts=10,
        backoff="5s exponential x2 capped at 15m; then dead-letter and scheduled provider polling",
        compensation="Quarantine unverifiable payload; never regress canonical status; poll provider "
                     "and create a reconciliation event rather than editing original event.",
        idempotency_key="webhook:{provider_code}:{payload_hash}",
    ),
    JobType.CLOSE_CASE: JobSpecification(
        job_type=JobType.CLOSE_CASE,
        trigger="Closure gate evaluates all mandatory conditions as satisfied",
        payload_required=("organisation_id","case_id","expected_row_version",
                          "closure_evaluation_hash"),
        max_attempts=4,
        backoff="2s, 10s, 30s, 120s",
        compensation="Case remains READY_FOR_CLOSURE if transaction fails. If downstream notification "
                     "fails, closure remains committed and notification retries independently. "
                     "If a later discrepancy appears, use controlled REOPEN, never rollback history.",
        idempotency_key="case:{case_id}:close:{closure_evaluation_hash}",
    ),
}


def get_job_spec(job_type: JobType) -> JobSpecification:
    return JOB_CATALOG[job_type]


def validate_payload(job_type: JobType, payload: dict[str, Any]) -> None:
    missing = [name for name in JOB_CATALOG[job_type].payload_required if payload.get(name) is None]
    if missing:
        raise ValueError(f"{job_type}: missing payload fields: {', '.join(missing)}")
