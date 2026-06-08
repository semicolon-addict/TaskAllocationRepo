import hashlib
import hmac
from dataclasses import dataclass
from enum import StrEnum
from typing import Mapping


class VerificationLevel(StrEnum):
    STRONG = "STRONG"
    CONTRACT_HEADER = "CONTRACT_HEADER"
    PATH_SECRET_AND_ALLOWLIST = "PATH_SECRET_AND_ALLOWLIST"
    UNVERIFIED = "UNVERIFIED"


@dataclass(frozen=True)
class VerificationResult:
    accepted: bool
    level: VerificationLevel
    reason: str | None


def _header(headers: Mapping[str, str], name: str) -> str | None:
    wanted = name.lower()
    for key, value in headers.items():
        if key.lower() == wanted:
            return value
    return None


def verify_hmac_sha256(
    *,
    headers: Mapping[str, str],
    body: bytes,
    signature_header: str,
    secret: bytes,
    prefix: str = "sha256=",
) -> VerificationResult:
    provided = _header(headers, signature_header)
    if not provided:
        return VerificationResult(False, VerificationLevel.UNVERIFIED, "signature header missing")
    expected = prefix + hmac.new(secret, body, hashlib.sha256).hexdigest()
    if not hmac.compare_digest(provided, expected):
        return VerificationResult(False, VerificationLevel.UNVERIFIED, "signature mismatch")
    return VerificationResult(True, VerificationLevel.STRONG, None)


def verify_shiprocket_webhook(
    *,
    headers: Mapping[str, str],
    body: bytes,
    path_secret_matches: bool,
    source_ip_allowed: bool,
    expected_contract_header_token: str | None,
) -> VerificationResult:
    # Do not invent an HMAC signature. Use a contract header only when the configured Shiprocket
    # account actually supports one; otherwise accept only the route-secret + edge-allowlist profile.
    if not path_secret_matches:
        return VerificationResult(False, VerificationLevel.UNVERIFIED, "path secret mismatch")
    if expected_contract_header_token:
        provided = _header(headers, "x-closureos-webhook-token")
        if provided and hmac.compare_digest(provided, expected_contract_header_token):
            return VerificationResult(True, VerificationLevel.CONTRACT_HEADER, None)
        return VerificationResult(False, VerificationLevel.UNVERIFIED, "contract token mismatch")
    if source_ip_allowed:
        return VerificationResult(
            True,
            VerificationLevel.PATH_SECRET_AND_ALLOWLIST,
            "terminal states require authenticated API reconciliation",
        )
    return VerificationResult(False, VerificationLevel.UNVERIFIED, "source network not allowed")


def verify_delhivery_webhook(
    *,
    headers: Mapping[str, str],
    body: bytes,
    path_secret_matches: bool,
    source_ip_allowed: bool,
    expected_contract_header_token: str | None,
) -> VerificationResult:
    # The exact token/header is supplied by the negotiated provider contract and stored as
    # configuration. Without it, the webhook remains notification-only until tracking reconciliation.
    if not path_secret_matches:
        return VerificationResult(False, VerificationLevel.UNVERIFIED, "path secret mismatch")
    if expected_contract_header_token:
        provided = _header(headers, "x-closureos-webhook-token")
        if provided and hmac.compare_digest(provided, expected_contract_header_token):
            return VerificationResult(True, VerificationLevel.CONTRACT_HEADER, None)
        return VerificationResult(False, VerificationLevel.UNVERIFIED, "contract token mismatch")
    if source_ip_allowed:
        return VerificationResult(
            True,
            VerificationLevel.PATH_SECRET_AND_ALLOWLIST,
            "terminal states require authenticated API reconciliation",
        )
    return VerificationResult(False, VerificationLevel.UNVERIFIED, "source network not allowed")
