# 0006 Production Readiness Gap Matrix

## Goal and User-Visible Outcome

Convert the current ClosureOS blueprint foundation into a clean-clone deployable production system
through small, reviewable vertical milestones. The first outcome is a verified discovery baseline and
ranked remediation matrix for database integrity, authorization, API, worker, delivery, asset return,
documents, CI/CD and deployment.

## Context and Applicable Documents

Applies root `AGENTS.md`, `RULES.md`, `PLANS.md`, nested `apps/api/AGENTS.md`,
`apps/web/AGENTS.md`, `apps/worker/AGENTS.md`, `packages/ui/AGENTS.md`, `tests/AGENTS.md`,
`docs/start-here/QUICK_START.md`, `docs/database/*`, `docs/architecture/*`, `docs/api/*`,
`docs/workflows/*`, `docs/testing/*` and the production-readiness acceptance criteria from the user
prompt.

Repository state discovered on 2026-06-06:

| Area | Current implementation |
|---|---|
| Applications | `apps/api` FastAPI reference slice, `apps/web` Next.js portal, `apps/worker` Python worker reference |
| Packages | `packages/ui`, `packages/design-tokens`, `packages/contracts/python` |
| Database source | Ordered SQL files under `docs/database/sql`; no executable migration runner such as Alembic |
| API framework | FastAPI with health/readiness and one foundation slice router |
| Frontend framework | Next.js app router with fixture and API data modes |
| Worker runtime | Protocol/runner scaffolding, no durable repository adapter loop in `main.py` |
| Auth mechanism | Keycloak realm templates plus claim parsing helper; route principal extraction is still missing |
| Object storage | MinIO in local compose and object-key schema fields; no implemented upload/download service |
| Deployment | Dockerfiles, compose blueprint, GitHub workflows; staging deploy contains echo-only steps |
| Observability | Request/correlation ID middleware and docs; no complete metrics/tracing implementation |
| Integrations | Courier/signing/payroll contracts and docs; no production provider adapters wired into workers |

## Baseline Validation Evidence

Commands run before this plan:

| Command | Result |
|---|---|
| `python tools\validate-blueprint.py` | Passed |
| `pnpm format:check` | Passed |
| `pnpm lint` | Passed after approving pnpm user-cache write |
| `pnpm typecheck` | Passed after approving pnpm user-cache write |
| `pnpm test` | Passed after approving pnpm user-cache write |
| `pnpm build` | Passed after approving pnpm user-cache write |
| `python -m pytest ..\..\tests\unit\api --cov=app --cov-fail-under=80` from `apps/api` | Tests passed, coverage failed: 77.53% below 80% |
| `python -m pytest ..\..\tests\unit\worker --cov=app --cov-fail-under=80` from `apps/worker` | Passed, 94.51% coverage |
| `$env:PYTHONPATH='packages/contracts/python'; python -m pytest tests\unit\contracts tests\contract tests\security` | Passed, with pytest cache write warning |
| `python -m pytest tests\integration -v` | Six tests skipped because `CLOSUREOS_TEST_DATABASE_URL` is unset |
| `docker version` | Failed: Docker Desktop Linux engine not running |
| `docker compose -f infra\docker\compose.blueprint.yml build` | Failed first on missing local env vars, then on Docker engine unavailable after approval |
| `pnpm e2e` | Failed 10 of 14 tests; suite is fixture-mode and stale against current UI |
| `python tools\anti-slop-check.py` | Passed |
| `gitleaks version` | Failed: `gitleaks` is not installed locally |

## Initial Gap Matrix

| Severity | Component | Business impact | Security impact | Proposed solution | Migration risk |
|---|---|---|---|---|---|
| P0 | Database tenant FKs | Cross-tenant relationships can be stored if a row's `organisation_id` matches the session but referenced UUID belongs to another tenant | Tenant data may be linked across organisations despite RLS | Add composite unique keys and composite FKs including `organisation_id` for tenant-owned relationships; add direct SQL negative tests | High; requires expand-and-contract, validation and backfill checks |
| P0 | API authentication | Production API routes cannot be used because `get_current_principal()` always returns 401 | No verified JWT signature, issuer, audience, disabled-user, membership or former-employee mapping enforcement | Implement OIDC/JWKS verifier, local identity lookup, disabled checks and scoped principal construction | Medium; no schema change if existing IAM model is sufficient |
| P0 | Frontend production data mode | API mode returns empty placeholder arrays and default identities; pages are not real production workflows | Users may see misleading empty states or default identities if deployed without fixture mode | Replace handwritten fallback with generated/typed API client and authenticated server data fetching; fail closed when sessions are missing | Low database risk, medium UX/API contract risk |
| P0 | Worker runtime | Worker exits after adapter check and never claims durable jobs | Outbox, documents, webhooks, ETA, virus scan and retention jobs do not run | Implement PostgreSQL job repository with `FOR UPDATE SKIP LOCKED`, leases, heartbeats and graceful loop | Medium; relies on job table indexes and RLS service context |
| P0 | Asset return domain | No asset inventory, baseline images, inspections, discrepancies or asset-return shipment schema/API exists | Asset evidence chain, deductions and return verification cannot be trusted | Add asset bounded context with immutable baselines, object-storage evidence metadata, inspections and discrepancy approvals | High; new tables, RLS, retention and tests |
| P0 | Delivery tracking | Current delivery model is third-party shipment-lite; no own-fleet, live location, route/ETA or package model | Tracking may expose either too little or unverified data; no driver privacy controls | Add provider-neutral tracking projections, own-fleet entities, location ingestion validation, ETA contracts and privacy policy enforcement | High; new tables and high-volume retention strategy |
| P1 | Database migration system | SQL files can be applied by tests, but there is no first-class clean-clone migration command | Operators cannot reliably promote schema changes or verify version state | Introduce executable migration runner or Alembic revisions over ordered SQL with zero-to-head and previous-to-head tests | Medium |
| P1 | RLS test matrix | Current integration tests cover only a small tenant/former/service subset and are skipped locally | Direct SQL bypass regressions can ship undetected | Add required RLS select/insert/update/delete, WITH CHECK, function/search_path and view tests with real PostgreSQL in CI/local compose | Low to medium |
| P1 | OpenAPI/contracts | `docs/api/openapi-skeleton.yaml` is not generated from FastAPI and lacks detailed schemas | Client/server drift and inconsistent errors | Generate OpenAPI from app, generate TS client, add stale-contract CI check | Low |
| P1 | Documents/downloads | Schema and docs exist, but no implemented protected-copy/watermark/download-grant service | Sensitive documents cannot be safely released | Implement document service and worker pipeline with reauth, watermark, encryption, signed URLs, audit and expiry | Medium |
| P1 | Deployment pipeline | `deploy-staging.yml` has echo-only migration/deploy/annotation steps | Clean clone is not actually deployable to staging/production | Replace placeholders with real task invocation, image digests, readiness verification and rollback hooks | Low database risk, medium operations risk |
| P1 | Container/local integration | Docker compose depends on local secrets and Docker daemon; no validated migration startup path was executed | Operators cannot trust day-one bootstrap | Add `.env.example` coverage, compose migration service and documented startup smoke | Low |
| P2 | API coverage gate | API tests pass but coverage gate fails at 77.53% | Lower confidence in repository/idempotency behavior | Add focused unit tests for PostgreSQL repository helper paths and event insertion logic | None |
| P2 | E2E fixture tests | Fixture-mode Playwright assertions are stale and fail 10 of 14 tests | CI noise can hide real regressions | Either update current fixture UI tests or replace with API-backed vertical-slice E2E once auth/API is ready | None |
| P2 | CI action pinning/scans | Workflows use version tags and local secret scan tool is absent | Supply-chain posture is weaker than production target | Pin or SHA-reference critical actions where policy requires; document local security tool install | None |
| P3 | Documentation drift | Catalog and ERD mention entities not present in SQL | Planning and audit reports can mislead implementers | Generate inventory/ERD from applied schema and mark aspirational docs as non-authoritative | Low |

## Proposed Architecture and Sequence

1. Stabilize validation by fixing failing API coverage and stale fixture E2E tests without weakening
   gates.
2. Make database migrations executable from a clean clone and generate an inventory from the actual
   applied schema.
3. Close cross-tenant FK gaps using composite constraints, backfill validation and RLS negative tests.
4. Implement production authentication and fail-closed frontend/API session handling.
5. Build the first API-backed vertical slice: case creation, workflow tasks, approval, audit and
   outbox.
6. Implement the durable PostgreSQL worker repository and outbox/job processors.
7. Add delivery tracking and asset-return bounded contexts in separate vertical slices.
8. Implement secure document generation/downloads after auth, object storage and workers are stable.
9. Replace placeholder deployment with real image, migration, readiness and rollback operations.

## Data Changes, Migration, Retention and Rollback

Early data work must be expand-and-contract. Composite tenant constraints should be introduced by
first adding supporting unique constraints and validation queries, then adding `NOT VALID` foreign
keys, validating them, and only then relying on them in application code. Asset, delivery-location,
document-copy and audit/evidence tables require explicit retention classes before production use.

Rollback before production may recreate disposable databases. After production data exists, use
forward fixes and compensating commands; do not destructively roll back audit, released-document or
tracking history.

## Failure, Idempotency and Recovery

Every material mutation must persist idempotency, business state, audit and outbox changes in one
transaction. External provider calls must be worker-driven after commit. Worker claims must use leases
and dead-letter permanent failures. Webhooks must be persisted before processing and reconciled by
polling when verification is weak.

## Security, Privacy and Authorization

API authorization must derive tenant and permissions from verified tokens and local IAM rows, never
from mutation request bodies. RLS remains a second boundary and must deny missing context. Former
employees are relationship-scoped to their own case, documents, shipment, support and asset-return
records. Driver live location must be collected only for active authorized delivery sessions and
exposed through shipment-scoped privacy projections.

## Observability

Add structured logs, metrics and traces for request ID, correlation ID, service, route/job type,
safe tenant reference, safe actor reference and error category. Exclude tokens, secrets, document
contents, raw addresses, webhook secrets and precise historic driver location from ordinary logs.

## Milestones

1. Baseline gap matrix and deterministic command report.
2. Green local lint, type, unit, build and API coverage gates.
3. Real PostgreSQL migration/RLS test path documented and passing.
4. Tenant composite FK remediation for core identity/case/workflow/doc/delivery relationships.
5. Production authentication and principal construction.
6. API-backed vertical slice and generated contracts.
7. Durable worker loop and outbox/job handlers.
8. Delivery tracking vertical slice.
9. Asset-return vertical slice.
10. Secure documents vertical slice.
11. Real staging deployment pipeline and clean-clone guide.

## Tests

Required tests must include database zero-to-head and previous-to-head migration checks, RLS direct
SQL denial, cross-tenant FK denial, idempotency races, API auth negative paths, worker lease/retry
paths, delivery webhook duplicates/out-of-order events, asset baseline/inspection/discrepancy paths,
secure document download audit and an API-backed end-to-end separation journey.

## Rollout and Rollback

Each milestone should ship behind a feature or route-level gate until its database, API, worker and
UI tests pass. Rollout order is database constraints, auth, API slice, worker effects, frontend
replacement, then provider integrations. Rollback is feature disablement plus forward data repair,
not deletion of committed history.

## Definition of Done

This plan is done when the gap matrix is reviewed, the baseline checks are reproducible, and the next
implementation milestone has green affected tests. The overall assignment is not done until the full
production-readiness definition in the user prompt is satisfied.
