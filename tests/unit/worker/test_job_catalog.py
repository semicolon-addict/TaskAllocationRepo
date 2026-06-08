import pytest

from app.job_catalog import JOB_CATALOG, validate_payload
from app.job_types import JobType


def test_required_minimum_jobs_are_registered() -> None:
    required = {
        JobType.GENERATE_DOCUMENT,
        JobType.ENCRYPT_PDF,
        JobType.SEND_NOTIFICATION,
        JobType.CREATE_COURIER_ORDER,
        JobType.RECONCILE_WEBHOOK,
        JobType.CLOSE_CASE,
    }
    assert required.issubset(JOB_CATALOG)


def test_payload_validation_reports_missing_fields() -> None:
    with pytest.raises(ValueError, match="missing payload fields"):
        validate_payload(JobType.CLOSE_CASE, {"case_id": "case"})
