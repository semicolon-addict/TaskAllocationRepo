# Database Design

PostgreSQL is authoritative. Normalize core workflow data; protect invariants with constraints; append
or version history; include `organisation_id` on tenant rows; keep runtime roles separate from owners;
store binaries in object storage; reserve JSONB for provider payloads, snapshots and optional metadata.

Logical schemas: `iam`, `org`, `employee`, `case_mgmt`, `workflow`, `approval`, `compliance`,
`document`, `delivery`, `notification`, `audit`, `integration`, `platform`.

Use UUID primary keys and separate human numbers such as `SEP-2026-PUN-001284`. Frequently edited
aggregates use row versions. Decisions/events append. Never cascade-delete operational history.
