# ClosureOS Repository Instructions for Codex

## Mission

Build a reliable post-employment compliance and delivery platform. Correctness, security,
auditability and recovery take priority over novelty and speed.

## Mandatory reading

Read this file, `RULES.md`, the closest nested `AGENTS.md`, relevant product/architecture/database
documents, and the task acceptance criteria before changing files.

## Planning

Use a written `PLANS.md` execution plan when work crosses modules, changes schema or access policy,
adds a dependency/provider, affects authentication/documents/money/audit/delivery, or exceeds four
focused engineering hours.

## Non-negotiable engineering rules

- Preserve modular-monolith boundaries.
- PostgreSQL is authoritative; Redis is never the source of truth.
- Store binaries in object storage, not database blobs.
- Every tenant-owned row carries `organisation_id`.
- Enforce object and field authorization server-side.
- Released document versions are immutable.
- External operations are idempotent and reconciled.
- Material business actions create audit and outbox records in the same transaction.
- Long-running work runs asynchronously.
- Failed automation remains visible.
- Dependencies require purpose, alternative, license, security and maintenance review.

## UI

- Use semantic tokens; no arbitrary colours, spacing, radii or motion.
- CSS and Motion for React are default. GSAP needs justification.
- Honour `prefers-reduced-motion`.
- Status uses text and icon, not colour alone.
- Every route handles loading, empty, error, denied and stale states.
- Former-employee screens remain simpler than internal operations screens.

## Validation

- Add tests for behaviour changes.
- Use real PostgreSQL for integration tests.
- Test cross-tenant and guessed-object denial.
- Test duplicate/out-of-order courier events.
- Test watermark, encryption, expiry and download audit.
- Run format, lint, types, unit, integration, affected E2E and final diff review.
- Report skipped checks and uncertainty honestly.

## Prohibited

No hardcoded identity rules, frontend-only authorization, direct provider calls from domain modules,
overwriting released files, destructive unplanned migrations, swallowed exceptions, deleted tests to
make CI green, or false completion claims.
