# Role-Based Portal Redesign Plan

## Goal and User-Visible Outcome

Replace the portal-picker login with a single ClosureOS entry point that resolves a registered email
to the correct workspace. Internal users share the same ERP portal with role-specific navigation and
capability hints. Former employees are routed to the simpler former-employee portal.

## Context and Applicable Documents

Applies `AGENTS.md`, `apps/web/AGENTS.md`, `RULES.md`, `PLANS.md`, `docs/product/personas-and-roles.md`,
`docs/architecture/authentication-authorization.md`, `docs/design-system`, `docs/api` and
`docs/assets/reference-images/README.md`.

Skills applied: repository intelligence, execution-plan authoring, design-system enforcement,
reference UI extraction, API contract review, access-control review, test generation, Playwright QA,
accessibility review, performance budget review and maintainability quality gate.

## Included and Excluded Scope

Included:

- Token-driven visual redesign for `/login` and the shared portal shells.
- Explicit fixture email registry for HR, manager, finance, admin and former-employee flows.
- Frontend API boundary for future login discovery/session resolution.
- Role-aware internal navigation and settings capability display.
- Tests for login routing, identity resolution and maintained accessibility.

Excluded:

- Backend identity-provider implementation.
- Global role assignment persistence.
- Replacing API authorization, RLS or session policy.
- Shipping or tracing reference images.

## Assumptions and Owner Questions

- Production must use the identity provider and backend session contracts, not browser-trusted role
  claims.
- Fixture login may store only a non-secret synthetic identity key in a cookie.
- Security owner must approve whether managers may assign team-scoped roles directly or only request
  role changes.
- Platform owner must decide the final login discovery endpoint shape.

## Proposed Architecture and Sequence

1. Add a small identity model with registered fixture emails, destination routes and capability
   mapping.
2. Add a client login form that resolves fixture emails locally or calls a future discovery endpoint
   in API mode.
3. Store only the fixture identity key in a cookie and route to the correct workspace.
4. Read that fixture identity server-side for shell labels, navigation and settings capability
   display.
5. Update tests and API-gap documentation.

## Data Changes, Migration, Retention and Rollback

No database or migration change. Rollback is a frontend revert. Fixture identity cookie can be
ignored or expired by signing out.

## Failure Modes, Idempotency and Recovery

Unknown emails show a denied/error state and do not route. API-mode discovery failures stay on login
with problem-detail messaging. Role assignment UI remains non-persistent until backend contracts
exist.

## Security, Privacy and Authorization

Frontend role visibility is not authorization. API and PostgreSQL RLS remain the enforcement
boundary. Fixture cookies are synthetic and must not contain tokens, organisation IDs or personal
secrets. Former employees continue to use the simpler portal.

## Logs, Metrics, Traces and Alerts

The future backend discovery endpoint must emit request/correlation IDs and audit denied discovery
attempts without revealing account existence. This frontend pass only preserves request IDs in the
API client.

## Milestones

1. Login redesign and fixture identity routing.
2. Role-aware internal shell and settings capability view.
3. API-gap documentation and tests.
4. Browser, accessibility and maintainability validation.

## Tests

- Unit tests for email identity resolution and destination mapping.
- Component tests for the login page.
- Playwright tests for manager, admin and former-employee routing.
- Existing axe checks for internal and former portals.

## Rollout, Feature Flag and Rollback

`NEXT_PUBLIC_DATA_MODE=fixtures` enables local fixture routing. Production defaults to API mode and
must use the backend discovery contract. Rollback is reverting these frontend files.

## Commands and Evidence Required

Run `pnpm format:check`, `pnpm lint`, `pnpm typecheck`, `pnpm test`, `pnpm build`, `pnpm e2e`,
`python tools/validate-blueprint.py` and `python tools/anti-slop-check.py`.
