# Non-Functional Requirements

- Deny-by-default security, tenant/object isolation and encryption.
- No committed work lost by worker restart.
- Duplicate requests and webhooks are safe.
- Provider outage does not block unrelated case work.
- Failed automation is visible and recoverable.
- WCAG 2.2 AA target and reduced motion.
- Typed contracts, reversible migrations and documented dependencies.
- Stateless replicas and asynchronous heavy work.

Initial budgets: normal API p95 under 400 ms, complex queue under 1 second, persisted webhook
acknowledgement under 500 ms, 95% document jobs under 60 seconds and employee LCP target under 2.5
seconds on representative conditions. Validate through tests rather than treating them as guarantees.
