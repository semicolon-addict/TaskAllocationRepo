# Integration Test Rules

Use disposable real PostgreSQL. SQLite is not a valid substitute. Verify transactions, constraints,
RLS, locking, outbox and migrations. Use realistic S3-compatible test storage.
