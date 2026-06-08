# ClosureOS Production Blueprint — Version 2

**Post-Employment Compliance, Secure Documents and Delivery Workflow Platform**

Version 2 closes the implementation-readiness gaps found in the first blueprint. It remains a
documentation-first foundation, but now includes concrete SQL, policy expressions, interfaces,
reference application/worker scaffolds, tests, CI workflows, identity configuration, operational
runbooks and measurable budgets.

## Version 2 additions

- More than 35 relational tables across domain schemas
- Concrete PostgreSQL RLS helper functions and policies
- Immutable employment-snapshot trigger and staged migration plan
- Minimal runnable FastAPI health/readiness foundation
- Worker job registry, retry taxonomy, durable job model and dead-letter handling
- Scheduler leader lock, heartbeat, failover and idempotent tick specification
- Explicit idempotency-key model and external-operation compensation matrix
- Courier adapter protocol, canonical status enum, error contract and webhook verification profiles
- Fully sequenced WeasyPrint → qpdf document pipeline
- Resolved PDF-password delivery policy
- Watermark placement and content specification
- Expanded design tokens, component inventory, Storybook structure and reduced-motion fallback
- Internal and former-employee Keycloak realm templates
- Machine-credential and session/token lifecycle policies
- Populated unit, integration, contract, E2E, security and performance test scaffolds
- GitHub Actions workflow definitions and deployment controls
- Detailed recovery, incident, on-call and SLA breach runbooks

## Start

1. Read `docs/start-here/QUICK_START.md`.
2. Read root and nested instruction files.
3. Review `VERSION_2_REMEDIATION_REPORT.md`.
4. Validate the archive with `python tools/validate-blueprint.py`.
5. Run reference unit tests with `python -m pytest tests/unit` after installing development dependencies.
6. Use the initial Codex prompt from the prior conversation to bootstrap the complete implementation.

## Local demo login

The web app defaults to fixture mode during local development when `NEXT_PUBLIC_DATA_MODE` is not
set. Use the synthetic demo account below:

| Role | Email | Password |
|---|---|---|
| Demo Admin | `demo.admin@demo-company.test` | `Demo@2026!` |

Additional fixture identities are available on the login screen. These credentials are development
fixtures only; production authentication remains with the approved identity provider.

## Workspace layout

| Path | Purpose |
|---|---|
| `apps/` | deployable applications such as web, API and worker |
| `packages/` | shared UI, contracts and design-token packages |
| `tests/` | unit, contract, integration, security, accessibility and performance tests |
| `infra/` | Docker, Keycloak and deployment infrastructure |
| `tools/` | repository automation, validation and local setup scripts |
| `docs/` | product, architecture, database, design, workflow and operating documentation |

> Prefer explicit, recoverable systems over novelty.
