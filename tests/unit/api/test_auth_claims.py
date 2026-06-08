import pytest

from app.core.auth_claims import TokenValidationError, VerifiedClaims


def test_verified_claims_require_org_role_subject_and_audience() -> None:
    claims = VerifiedClaims.from_payload(
        {
            "sub": "user-1",
            "org_id": "org-a",
            "principal_type": "internal",
            "roles": ["hr-officer"],
            "iss": "https://issuer.test/internal",
            "aud": ["closureos-api"],
            "jti": "token-1",
            "exp": 9999999999,
        },
        expected_issuer="https://issuer.test/internal",
        expected_audience="closureos-api",
    )
    assert claims.organisation_id == "org-a"
    assert "hr-officer" in claims.roles


def test_verified_claims_reject_wrong_audience() -> None:
    with pytest.raises(TokenValidationError):
        VerifiedClaims.from_payload(
            {
                "sub": "user-1",
                "org_id": "org-a",
                "principal_type": "internal",
                "roles": [],
                "iss": "https://issuer.test/internal",
                "aud": ["other-api"],
                "jti": "token-1",
                "exp": 9999999999,
            },
            expected_issuer="https://issuer.test/internal",
            expected_audience="closureos-api",
        )
