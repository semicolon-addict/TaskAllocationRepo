# Asynchronous Job Registry

The machine-readable registry is `async-job-registry.json`; the typed reference is
`apps/worker/app/job_catalog.py`.

## General execution contract

1. The business transaction inserts outbox/job and audit state.
2. A worker claims by priority and `available_at` using `FOR UPDATE SKIP LOCKED`.
3. The worker sets a 60-second lease and heartbeats every 20 seconds for long work.
4. The handler validates the schema and idempotency key before a side effect.
5. Success, retry or dead-letter state commits atomically.
6. A retry never assumes the prior external request failed; it first reconciles by stable merchant or
   operation reference where the provider supports lookup.
7. Terminal failure creates an actionable dead-letter record and alert.

## Failure classes

- **Transient:** network, 5xx, storage unavailable.
- **Rate limited:** provider 429 or quota response; honour bounded Retry-After.
- **Conflict reconcile:** result is ambiguous and must be queried before retry.
- **Validation:** payload or source data invalid; no automatic retry.
- **Authentication:** credential/configuration problem; no automatic retry until rotated.
- **Security:** signature, tenant or integrity failure; quarantine and incident.
- **Permanent:** provider or policy rejects the operation.

## Compensation principle

Do not attempt distributed database rollback. Use forward compensation and reconciliation:

- preserve the original business/audit history;
- append a compensating command or state;
- clean only temporary, unreferenced objects;
- never remove an externally created order until its identity is known;
- never overwrite a released document;
- never undo a case closure by deleting history—use `REOPEN`.
