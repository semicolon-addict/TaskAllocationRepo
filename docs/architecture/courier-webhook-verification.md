# Provider-Specific Webhook Verification

Webhook verification is a layered profile, not a single boolean. Exact header names and IP ranges are
configuration, not hard-coded source.

## Shiprocket profile

1. Endpoint URL contains a 256-bit random path secret stored in the secret manager.
2. Require HTTPS and an exact provider-account route.
3. When the commercial webhook configuration supports a custom authentication header, compare the
   configured token in constant time.
4. Optionally enforce current published/contracted source IP allowlist at the edge; never rely on IP
   alone.
5. Enforce content type, 1 MiB body limit, timestamp plausibility where present and SHA-256 payload
   replay detection.
6. Store `verification_level`:
   - `STRONG` when a provider cryptographic signature is contractually available and validates;
   - `CONTRACT_HEADER` when a shared custom header validates;
   - `PATH_SECRET_AND_ALLOWLIST` when only path secret plus edge controls validate.
7. Under weaker levels, webhook events are hints. Terminal states require authenticated tracking-API
   reconciliation before closure or proof-of-delivery actions.

## Delhivery profile

1. Use a separate 256-bit endpoint path secret per Delhivery account.
2. Validate any contract-provided token/header in constant time.
3. Apply contracted source-network allowlist at WAF when supplied.
4. Verify body size/type, payload schema, event/waybill identity and replay hash.
5. Persist before business processing.
6. Terminal states require authenticated tracking or proof-of-delivery API confirmation unless a
   cryptographic signature profile is explicitly enabled by contract.

## Common response

- Valid syntactic webhook: persist and return 202 quickly.
- Invalid secret/header or impossible tenant/account mapping: return 401/403 and security audit.
- Valid transport but unknown shipment/status: persist as Quarantined and return 202 to avoid retry
  storms.
- Never log raw phone, address, tokens or full provider payload.
