# Durable Jobs and Transactional Outbox

Business state, audit and outbox rows commit in one PostgreSQL transaction. Workers claim available
work with `FOR UPDATE SKIP LOCKED`, leases and retry timestamps. Handlers are idempotent and record
attempts.

The first release can use PostgreSQL-backed jobs at expected volume. A broker may be introduced later,
but PostgreSQL remains reconciliation authority.

Required job fields: ID, type/schema version, aggregate, idempotency key, payload, available time,
lease owner/expiry, attempts, status, last error and completion time.
