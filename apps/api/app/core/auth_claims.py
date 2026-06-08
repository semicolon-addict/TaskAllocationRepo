from dataclasses import dataclass
from typing import Any


class TokenValidationError(ValueError):
    pass


@dataclass(frozen=True)
class VerifiedClaims:
    subject: str
    organisation_id: str
    principal_type: str
    roles: frozenset[str]
    issuer: str
    audience: frozenset[str]
    token_id: str
    expires_at: int

    @classmethod
    def from_payload(
        cls,
        payload: dict[str, Any],
        *,
        expected_issuer: str,
        expected_audience: str,
    ) -> "VerifiedClaims":
        required = ("sub", "org_id", "principal_type", "exp", "jti", "iss")
        missing = [name for name in required if not payload.get(name)]
        if missing:
            raise TokenValidationError(f"missing required claims: {', '.join(missing)}")
        if payload["iss"] != expected_issuer:
            raise TokenValidationError("unexpected issuer")

        raw_aud = payload.get("aud", [])
        audiences = {raw_aud} if isinstance(raw_aud, str) else set(raw_aud)
        if expected_audience not in audiences:
            raise TokenValidationError("unexpected audience")

        raw_roles = payload.get("roles", [])
        if not isinstance(raw_roles, list) or not all(isinstance(x, str) for x in raw_roles):
            raise TokenValidationError("roles must be a list of strings")

        return cls(
            subject=str(payload["sub"]),
            organisation_id=str(payload["org_id"]),
            principal_type=str(payload["principal_type"]),
            roles=frozenset(raw_roles),
            issuer=str(payload["iss"]),
            audience=frozenset(audiences),
            token_id=str(payload["jti"]),
            expires_at=int(payload["exp"]),
        )
