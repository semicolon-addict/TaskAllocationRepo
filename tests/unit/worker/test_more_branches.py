import hashlib
import hmac
from datetime import UTC, datetime

import pytest

from app.courier_verification import (
    VerificationLevel,
    verify_delhivery_webhook,
    verify_hmac_sha256,
    verify_shiprocket_webhook,
)
from app.document_security import WatermarkContext
from app.errors import FailureClass, JobFailure
from app.job_catalog import get_job_spec
from app.job_types import JobType
from app.retry import RetryPolicy
from app.scheduler import advisory_lock_key, schedule_window_key


def test_hmac_verification_success_and_failure() -> None:
    secret = b"secret"
    body = b"{}"
    signature = "sha256=" + hmac.new(secret, body, hashlib.sha256).hexdigest()
    assert verify_hmac_sha256(
        headers={"x-signature": signature},
        body=body,
        signature_header="x-signature",
        secret=secret,
    ).level is VerificationLevel.STRONG
    assert not verify_hmac_sha256(
        headers={"x-signature": "wrong"},
        body=body,
        signature_header="x-signature",
        secret=secret,
    ).accepted


def test_provider_verification_rejects_bad_path_or_network() -> None:
    assert not verify_shiprocket_webhook(
        headers={},
        body=b"{}",
        path_secret_matches=False,
        source_ip_allowed=True,
        expected_contract_header_token=None,
    ).accepted
    assert not verify_delhivery_webhook(
        headers={},
        body=b"{}",
        path_secret_matches=True,
        source_ip_allowed=False,
        expected_contract_header_token=None,
    ).accepted


def test_rate_limit_uses_retry_after_and_attempt_limit() -> None:
    policy = RetryPolicy(max_attempts=2)
    failure = JobFailure(FailureClass.RATE_LIMITED, "slow", retry_after_seconds=77)
    assert policy.delay_seconds(attempt_number=1, stable_key="x", failure=failure) == 77
    assert not policy.should_retry(attempt_number=2, failure=failure)


def test_document_footer_and_job_spec() -> None:
    context = WatermarkContext(
        classification="restricted",
        recipient_display_name="Synthetic",
        case_number="SEP-1",
        copy_id="COPY-1",
        downloaded_at=datetime(2026, 6, 5, tzinfo=UTC),
    )
    assert "Page 1/2" in context.footer(1, 2)
    assert get_job_spec(JobType.CLOSE_CASE).max_attempts == 4


def test_scheduler_rejects_naive_time_and_has_stable_lock_key() -> None:
    with pytest.raises(ValueError):
        schedule_window_key("x", datetime(2026, 6, 5))
    assert advisory_lock_key("closureos:scheduler:v1") == advisory_lock_key(
        "closureos:scheduler:v1"
    )
