---
name: database-migration-review
description: "Use for every ClosureOS schema, index, RLS, constraint, partition, backfill or retention change."
---


# Database Migration Review

Review invariant/model, tenant/RLS, lock/rewrite risk, index/query impact, expand-migrate-contract,
restartable backfill, recovery, zero-to-head/previous-to-head tests and audit/retention effects. Reject
SQLite-only validation and destructive unreviewed cascades.
