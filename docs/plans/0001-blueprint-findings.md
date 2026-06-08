# 0001 Blueprint Findings

## Critical

- No executable Alembic migration source exists, while `docs/database/schema-outline.sql` says real
  changes must be Alembic migrations and `docs/database/sql` is described elsewhere as the complete
  implementation foundation. A migration source-of-truth owner decision is required before app
  implementation.
- PostgreSQL integration tests could not run locally because no PostgreSQL test URL was configured and
  Docker Desktop was not running. The schema, RLS, immutability and seed claims therefore remain
  unproven in this environment.

## High

- Tenant-owned foreign keys generally reference only UUID primary keys, not composite
  `(organisation_id, id)` keys. This leaves tenant consistency dependent on application/RLS logic
  instead of database constraints.
- `delivery.shipments.canonical_status` and `delivery.shipment_events.canonical_status` have no check
  constraint, while the Python courier contract defines a larger canonical enum. Invalid or
  misspelled delivery states can be stored.
- The documented combined Python check pattern is fragile because `apps/api/app` and
  `apps/worker/app` are both top-level `app` packages. Running all tests or mypy without package
  isolation causes import collisions.
- `pnpm install --frozen-lockfile` could not run before a lockfile existed. A `pnpm-lock.yaml` was
  generated locally and should be tracked if pnpm remains the package manager.
- `pnpm test` fails because frontend coverage thresholds are below configured requirements.
- `pnpm format:check` fails for `apps/web/app/page.test.tsx`,
  `packages/ui/src/component-contracts.ts`, `packages/ui/story-matrix.json` and `turbo.json`.
- The API authentication scaffold parses payload claims but does not yet validate JWKS signature,
  issuer key rotation, token time claims, not-before, local identity mapping or disabled identity
  state. It is not production authorization.

## Medium

- `tools/seed-local-and-ci.sql` is a psql meta-command wrapper, not plain SQL. `pglast` rejects it,
  so SQL validation must either skip wrapper files or execute them through `psql`.
- The backend workflow uses `uv sync --extra dev` inside app directories but no `uv.lock` files are
  present. This is executable, but not dependency-reproducible.
- The frontend CI uses `pnpm install --no-frozen-lockfile`, which allows dependency drift.
- `apps/web/tsconfig.json` was modified by `next build` to include Next-generated type paths and
  `jsx: react-jsx`. Treat this as required project configuration or pin it explicitly before CI.
- `docs/database/schema-outline.sql` still defines only two conceptual tables and can confuse new
  implementers unless marked clearly as non-authoritative or moved to historical docs.
- `delivery.courier_providers` is global and has no RLS. That may be acceptable as a public catalogue,
  but the design should state that explicitly.
- Document and provider pipelines are well specified, but no executable adapter implementations or
  sandbox contract tests exist yet.

## Low

- Several Markdown files contain mojibake in rendered text for punctuation and arrows. This does not
  block execution but indicates encoding hygiene needs cleanup.
- `CODEOWNERS` and the on-call runbook still contain placeholder ownership text.
- Frontend tests are very small relative to configured coverage thresholds, so the threshold failure
  is expected until real screens/components exist.
- Generated local cache and coverage output appeared during validation but is ignored by `.gitignore`.

## Informational

- SQL files under `docs/database/sql` parse successfully with `pglast`.
- Keycloak realm JSON, design token JSON, job registry JSON and GitHub Actions YAML parse locally.
- API unit tests pass with API-specific `PYTHONPATH`.
- Worker and security tests pass after installing declared test dependencies.
- Contract tests pass with contracts and worker packages on `PYTHONPATH`.
- Frontend lint, typecheck and production build pass after package installation.
- `python tools/anti-slop-check.py` passes.
- `python tools/validate-blueprint.py` passes after the bootstrap tooling fix for UTF-8 reads and
  generated-folder exclusions.

## Requires business owner

- Exact HR retention exceptions by document type.
- Payroll field mapping, settlement batch schedule and employee-visible settlement line policy.
- Approved signatories and signing templates.
- Former-employee grace-period enablement by organisation policy.
- Manual courier fallback operating procedure and exception approval path.

## Requires security/legal review

- Production courier account activation, data sharing, webhook verification controls and provider
  privacy terms.
- Signing provider activation, document evidentiary requirements and certificate retention.
- Enterprise IdP metadata, break-glass process and token/session policy.
- Protected document password fallback by verified SMS.
- Legal hold release authority, deletion approval and retention exceptions.
