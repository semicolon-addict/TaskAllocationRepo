import json
from pathlib import Path


def test_required_job_types_have_compensation_and_idempotency() -> None:
    root = Path(__file__).resolve().parents[2]
    registry = json.loads(
        (root / "docs/architecture/async-job-registry.json").read_text(encoding="utf-8")
    )
    jobs = {item["job_type"]: item for item in registry["jobs"]}
    required = {
        "generate_document",
        "encrypt_pdf",
        "send_notification",
        "create_courier_order",
        "reconcile_webhook",
        "close_case",
    }
    assert required.issubset(jobs)
    for name in required:
        assert jobs[name]["compensation"]
        assert jobs[name]["idempotency_key"]
