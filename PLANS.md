# Execution Plan Standard

Every substantial plan contains:

1. Goal and user-visible outcome
2. Context and applicable documents
3. Included and excluded scope
4. Assumptions and owner questions
5. Proposed architecture and sequence
6. Data changes, migration, retention and rollback
7. Failure modes, idempotency and recovery
8. Security, privacy and authorization
9. Logs, metrics, traces and alerts
10. Small independently verifiable milestones
11. Tests mapped to acceptance criteria and risk
12. Rollout, feature flag and rollback
13. Commands and evidence required for completion

## 2026-06-07 Demo Login, Seed Data and Delivery Dashboard Repair

1. Goal and user-visible outcome
   - A local demo company, demo admin and former employee fixture can log in from `/login` using the visible email/password pair and reach the correct dashboard.
   - Internal dashboard and delivery pages look closer to the supplied ERP/tracking references while preserving ClosureOS authorization, audit and status rules.
2. Context and applicable documents
   - `AGENTS.md`, `RULES.md`, `apps/web/AGENTS.md`, `apps/api/AGENTS.md`, `packages/ui/AGENTS.md`, `tests/AGENTS.md`.
   - `docs/architecture/authentication-authorization.md`, `docs/database/rls-policies.md`, `docs/database/sql/010_core_schema.sql`, `docs/database/sql/020_security_functions_and_rls.sql`, `docs/database/sql/021_role_class_policies.sql`.
   - `docs/design-system/*`, `docs/workflows/courier-delivery.md`, `docs/architecture/courier-integration.md`, `docs/product/acceptance-criteria-catalog.md`.
3. Included and excluded scope
   - Included: deterministic demo seed data, fixture login credentials, internal dashboard, internal delivery tracking, employee delivery tracking, focused tests.
   - Excluded: production identity-provider integration, new password storage table, provider API calls, schema migrations, real courier secrets, document binary storage.
4. Assumptions and owner questions
   - Local development remains fixture based unless `NEXT_PUBLIC_DATA_MODE` is switched to API mode.
   - The demo password is a development-only unlock phrase displayed on the fixture login page; production must continue using approved identity providers.
5. Proposed architecture and sequence
   - Keep fixture authentication in `apps/web/lib/identity.ts` and align it with SQL seed identities.
   - Make `tests/fixtures/seed_test_data.sql` describe `Demo Company`, `Demo Admin`, demo staff and former employee rows using existing tables and role permissions.
   - Extend typed fixture data for delivery orders and case-stage summaries, then render them through existing web components.
6. Data changes, migration, retention and rollback
   - Data-only seed change; no schema migration.
   - Rollback is reverting the fixture SQL and web fixture changes.
7. Failure modes, idempotency and recovery
   - Fixture login denies unknown email/password combinations.
   - Seed remains deterministic and synthetic; no production personal data.
8. Security, privacy and authorization
   - No frontend-only authorization claims for production mode.
   - Demo credentials are development fixture data only.
   - Delivery views show canonical statuses and masked recipient details; raw provider data remains internal-only.
9. Logs, metrics, traces and alerts
   - No new runtime telemetry for fixture-only pages.
   - Failed automation stays visible on the dashboard.
10. Small independently verifiable milestones

- Demo credentials resolve in tests.
- Seed contains `DEMO` organisation and role grants.
- Dashboard and delivery pages render accessible headings, lists and status text.

11. Tests mapped to acceptance criteria and risk

- Unit: identity password verification and delivery component rendering.
- Integration: seed contains demo tenant and cross-tenant fixtures.
- E2E/browser: login with demo admin, dashboard visible, delivery tracking visible.

12. Rollout, feature flag and rollback

- Controlled by existing fixture mode; no production rollout.

13. Commands and evidence required for completion

- `pnpm --filter @closureos/web test`
- `python -m pytest tests/integration/test_schema_and_seed.py` when local PostgreSQL is available.
- `python tools/anti-slop-check.py`
- Browser verification of `/login`, `/internal`, `/internal/deliveries` and `/portal/delivery`.

## 2026-06-07 Premium Front-End Proportion Pass

1. Goal and user-visible outcome
   - Login, internal dashboard and delivery tracking feel more polished, proportional and premium while staying operational and accessible.
2. Context and applicable documents
   - `AGENTS.md`, `RULES.md`, `apps/web/AGENTS.md`, `docs/design-system/*`.
3. Included and excluded scope
   - Included: visual composition, spacing, shell polish, dashboard cards, queue table, delivery tracking layout and responsive behavior.
   - Excluded: schema changes, authorization changes, external providers, new dependencies and production identity behavior.
4. Assumptions and owner questions
   - The style should preserve ClosureOS tokens and reference-inspired ERP density instead of becoming a marketing landing page.
5. Proposed architecture and sequence
   - Use existing React components and CSS token layers; avoid new packages.
   - Improve hierarchy through page chrome, surfaces, table density, action affordances and responsive rules.
6. Data changes, migration, retention and rollback
   - No data or migration changes. Rollback is reverting web component and stylesheet edits.
7. Failure modes, idempotency and recovery
   - Visual changes must not hide status text, controls or fixture-mode warnings.
8. Security, privacy and authorization
   - No frontend-only authorization claims and no new sensitive data exposure.
9. Logs, metrics, traces and alerts
   - No telemetry changes.
10. Small independently verifiable milestones

- Login page renders balanced two-column desktop and single-column mobile.
- Internal dashboard keeps accessible navigation and no overlap.
- Delivery tracking stays readable and employee-safe.

11. Tests mapped to acceptance criteria and risk

- Web unit tests, typecheck, lint, format check, anti-slop check and Playwright Chromium suite.

12. Rollout, feature flag and rollback

- Fixture/local UI polish only; no production rollout flag added.

13. Commands and evidence required for completion

- `pnpm --filter @closureos/web test`
- `pnpm --filter @closureos/web typecheck`
- `pnpm --filter @closureos/web lint`
- `pnpm format:check`
- `python tools/anti-slop-check.py`
- `pnpm e2e --project=chromium`
