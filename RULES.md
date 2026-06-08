# Master Rules

## Product

1. ClosureOS is not a complete HRMS or payroll engine.
2. Employment end, compliance, settlement, document release, delivery and archival are separate states.
3. Exceptions are structured records.
4. Every integration has a manual fallback.
5. AI may not approve, reject, calculate deductions, waive requirements or release documents in MVP.

## Reliability

1. State transitions are explicit.
2. Retryable operations are idempotent.
3. Webhooks are persisted before processing.
4. Workers restart without losing committed work.
5. Failed jobs remain actionable.
6. Backups count only after a successful restore drill.

## Security

1. Deny by default.
2. Prefer approved identity providers over application-managed passwords.
3. Enforce tenant, role, relationship, attribute and field scope.
4. Separate technical administration from unrestricted HR-data access.
5. Secrets never enter source control or logs.
6. Sensitive downloads use reauthentication and short-lived access.
7. Confidential copies use personalised watermark and strong PDF encryption.
8. Personal facts are not document passwords.

## Data

PostgreSQL is authoritative. Use constraints, `TIMESTAMPTZ`, `NUMERIC`, versioning and controlled
retention. Do not cascade-delete cases, approvals, released documents or audit history.

## Design

Calm and readable beats flashy. Use navy/teal, light operational surfaces, tables for internal work,
guided journeys for former employees and minimal purposeful motion.

## Delivery

Share minimum recipient data, translate provider statuses, reconcile webhooks, preserve delivery
order history and treat proof of delivery as protected evidence.
