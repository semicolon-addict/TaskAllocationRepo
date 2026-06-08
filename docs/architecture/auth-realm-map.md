# Keycloak Realm Map

## `closureos-internal`

Users: HR, managers, finance, IT, administration, legal, document control, delivery coordination and
auditors. It brokers the organisation's enterprise OIDC or SAML identity provider. Local passwords are
disabled in production except audited break-glass administration.

Session:

- access token: 10 minutes;
- SSO idle: 8 hours;
- SSO maximum: 12 hours;
- refresh/token rotation enabled by the client library;
- step-up authentication required for release, waiver, bulk export and break-glass.

## `closureos-former`

Users: former employees only. Invitation is sent to a verified personal email. The first login uses a
temporary one-time invitation, email verification and TOTP or WebAuthn enrollment for protected
documents.

Session:

- access token: 5 minutes;
- SSO idle: 30 minutes;
- SSO maximum: 2 hours;
- no offline tokens and no Remember Me;
- fresh authentication less than 5 minutes old for password reveal or restricted download.

## `closureos-service`

Users: no humans. One confidential client/service account per workload and environment.

- access token: 5 minutes;
- client credentials only;
- no browser/direct password grant;
- no refresh token reliance;
- narrow audience and realm role.

## Required API claims

The API validates signature/JWKS, `iss`, `aud`, `exp`, `nbf` when present, `iat`, `jti`, `sub`,
`org_id`, `principal_type` and `roles`.

- `sub`: mapped to `iam.user_identities`.
- `org_id`: must equal the database identity mapping; a token alone cannot create tenant context.
- `principal_type`: internal, former_employee or service.
- `roles`: coarse role input; database permission/relationship policy remains authoritative.
- `aud`: must contain `closureos-api`.

Unknown issuer, audience, missing organisation or disabled identity fails closed.
