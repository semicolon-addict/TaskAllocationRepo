# Idempotency-Key Strategy

## Client commands

The API requires an `Idempotency-Key` for case creation, approval, document release, protected-copy
request, courier creation/cancellation and case closure.

Storage key:

```text
organisation_id + operation_code + caller_supplied_key
```

The server stores SHA-256 of canonical request JSON, aggregate reference, status, response summary and
expiry in `platform.idempotency_keys`.

- Same key and same request: return the stored in-progress/completed result.
- Same key and different request hash: HTTP 409 `IDEMPOTENCY_KEY_REUSED`.
- In-progress older than operation timeout: reconcile before retry.
- Failed-retryable: repeat with same key.
- Failed-terminal: return the stored terminal outcome; a corrected request needs a new key.

## Internal jobs

Internal keys are deterministic and derive from stable business identities, not random attempt IDs.
Examples:

- `document-version:{version}:generate:{input_hash}`
- `document-copy:{copy_id}:protect:{master_hash}`
- `courier:{provider}:{delivery_order}:{package_hash}`
- `webhook:{provider}:{payload_hash}`
- `case:{case_id}:close:{evaluation_hash}`

## Retention

Keep command idempotency rows for at least 30 days, courier keys for 400 days and document-release/
closure keys for the lifetime of the case. Retention is configurable but cannot expire while provider
reconciliation remains possible.
