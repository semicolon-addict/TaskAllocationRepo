# Machine Credential Lifecycle

## Issuance

- One service-account client for each workload and environment.
- Client ID encodes service and environment, never tenant secrets.
- Credentials are generated in the secret manager, not committed to realm JSON.
- Audience is `closureos-api`; roles are minimal.
- Production issuance requires service owner and security approval.

## Token policy

- OAuth2 client credentials.
- Access token lifetime: 5 minutes.
- No human roles, browser flows, direct grants or offline token.
- API maps client `sub` to a service identity and verifies `org_id` or an explicit allowed-tenant
  scope for multi-tenant integration workers.

## Rotation

- Rotate client secrets every 90 days and within 24 hours after staff/provider access change.
- Use a 24-hour dual-secret overlap where supported.
- Deploy new secret, verify token issuance/health, then revoke old secret.
- Record rotation time, actor and client fingerprint without storing the secret.

## Revocation

Immediately disable the client, revoke sessions/not-before and rotate dependent credentials after
suspected compromise. Quarantine queued work from the identity until reviewed.

## Preferred future mode

Use private-key JWT or workload identity federation instead of shared client secrets when the hosting
and Keycloak configuration is approved.
