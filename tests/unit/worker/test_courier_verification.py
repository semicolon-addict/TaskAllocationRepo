from app.courier_verification import (
    VerificationLevel,
    verify_delhivery_webhook,
    verify_shiprocket_webhook,
)


def test_shiprocket_contract_token_is_constant_time_profile() -> None:
    result = verify_shiprocket_webhook(
        headers={"X-ClosureOS-Webhook-Token": "expected"},
        body=b"{}",
        path_secret_matches=True,
        source_ip_allowed=True,
        expected_contract_header_token="expected",
    )
    assert result.accepted
    assert result.level == VerificationLevel.CONTRACT_HEADER


def test_delhivery_weak_profile_requires_api_reconciliation() -> None:
    result = verify_delhivery_webhook(
        headers={},
        body=b"{}",
        path_secret_matches=True,
        source_ip_allowed=True,
        expected_contract_header_token=None,
    )
    assert result.accepted
    assert result.level == VerificationLevel.PATH_SECRET_AND_ALLOWLIST
    assert "reconciliation" in (result.reason or "")
