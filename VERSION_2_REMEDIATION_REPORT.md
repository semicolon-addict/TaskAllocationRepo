# Version 2 Remediation Report

| Reported gap | Resolution |
|---|---|
| Only two tables | Added complete SQL DDL covering organisation, identity, employees, snapshots, cases, workflow, approvals, exceptions, documents, delivery, audit, idempotency, outbox, jobs and scheduler |
| RLS only conceptual | Added executable helper functions and explicit policies for core protected tables |
| Snapshot migration absent | Added immutable trigger, supersession model and expand/backfill/contract migration runbook |
| Worker/API empty | Added FastAPI foundation and pure-Python worker/scheduler reference scaffolds |
| Job registry/retry/DLQ absent | Added typed job registry, retry classes, exponential backoff and dead-letter contract |
| Scheduler heartbeat absent | Added dedicated-session advisory-lock, heartbeat, readiness and failover specification |
| Compensation missing | Added multi-step compensation and reconciliation matrix |
| Idempotency unclear | Added key composition, request hashing, retention, response replay and table definition |
| Courier references incomplete | Added protocol, enums, errors, status mappings and provider webhook verification profiles |
| Document flow incomplete | Added stepwise pipeline, intermediate states, cleanup/reconciliation and validation gates |
| Password channel undecided | Resolved to authenticated one-time portal reveal after reauthentication; verified SMS is fallback |
| Watermark unspecified | Added exact content, placement, opacity, repetition and copy-ID requirements |
| Design system too small | Expanded tokens, inventory, story map and reduced-motion fallback |
| Keycloak not configured | Added internal and former-employee realm JSON templates |
| Credential lifecycle absent | Added issuance, rotation, expiry and revocation policy |
| Test folders empty | Added executable/reference test files, fixture strategy and seed SQL |
| Performance thresholds absent | Added endpoint, worker, browser, database and reliability budgets |
| CI workflows empty | Added blueprint, backend, frontend, security, container and staging workflow definitions |
| Runbooks too short | Replaced with detailed recovery steps, validation, escalation and closure |
| No on-call/SLA process | Added severity model, on-call path and SLA breach runbook |
