# ClosureOS Website Execution Plan

## Goal and User-Visible Outcome

Create a polished, responsive ClosureOS website with two distinct experiences: an internal operations
portal for post-employment workflow teams and a simpler former-employee portal for journey, tasks,
documents, settlement and delivery visibility.

## Context and Applicable Documents

Applies `AGENTS.md`, `apps/web/AGENTS.md`, `packages/ui/AGENTS.md`, `RULES.md`, `PLANS.md`,
`docs/product`, `docs/architecture`, `docs/design-system`, `docs/api`, `docs/workflows`,
`docs/assets/reference-images/README.md` and `docs/assets/reference-images/reference-manifest.csv`.

Skills applied: repository intelligence, execution-plan authoring, design-system enforcement,
reference UI extraction, motion implementation, API contract review, access-control review,
test generation, Playwright QA, accessibility review, performance budget review and maintainability
quality gate.

## Included Scope

- Design-token CSS variable mapping and global layout foundations.
- Internal and former-employee application shells.
- Public/auth routes: `/login`, `/select-portal`, `/auth/callback`, `/access-denied`,
  `/session-expired`, `/maintenance`.
- Internal routes under `/internal`.
- Former-employee routes under `/portal`.
- Shared ClosureOS components listed in the task.
- Typed API client and explicit development fixture mode.
- Component, API-client, fixture, accessibility and Playwright fixture-mode tests.
- Storybook-compatible stories and static story index.

## Excluded Scope

- Backend redesign or new backend endpoints.
- Real identity-provider redirects beyond UI state and documented API gaps.
- Direct provider calls from the browser.
- Payroll calculation, PDF generation, courier execution or document password delivery.
- Shipping reference images or proprietary design copies.

## Assumptions and Owner Questions

- `NEXT_PUBLIC_DATA_MODE=fixtures` is allowed only for development, tests and Storybook.
- Production defaults to API mode and must not silently fall back to fixtures.
- Backend owners must provide missing list/detail endpoints before fixture-backed screens become
  production-complete.
- Security owner must approve exact former-employee field visibility for settlement, documents and
  delivery before live data exposure.

## Website Information Architecture

Public entry points lead to portal selection and identity-provider redirect states. Internal users land
on a dense operations dashboard and navigate through cases, queues, approvals, exceptions, documents,
deliveries, audit and settings. Former employees land on a simple journey-oriented home and navigate
to tasks, documents, settlement, delivery, messages/profile/support.

## Route Structure

- Public: `/`, `/login`, `/select-portal`, `/auth/callback`, `/access-denied`, `/session-expired`,
  `/maintenance`.
- Internal: `/internal`, `/internal/cases`, `/internal/cases/[caseId]`, `/internal/tasks`,
  `/internal/approvals`, `/internal/exceptions`, `/internal/documents`, `/internal/deliveries`,
  `/internal/audit`, `/internal/settings`.
- Former employee: `/portal`, `/portal/journey`, `/portal/tasks`, `/portal/documents`,
  `/portal/settlement`, `/portal/delivery`, `/portal/messages`, `/portal/profile`, `/portal/support`.

## Shells

Internal shell uses a dark navy sidebar, top command/search, organisation and user context,
automation indicators, breadcrumbs and responsive drawer behavior. Former shell uses a compact
header, current case context, simple navigation and support/sign-out actions.

## Component Architecture

`apps/web/components` owns concrete UI components, `apps/web/lib` owns status/date formatting,
API client, fixtures and presentation models. Components use semantic CSS variables only. Shared
status, classification, date, money and problem-detail handling are centralized.

## API Integration Strategy

Use one `fetchJson` API client with typed request/response models, correlation IDs, abort support,
problem-detail mapping, idempotency keys for commands and no blind command retry. Safe reads may retry
once. Missing endpoints use fixture repositories only when `NEXT_PUBLIC_DATA_MODE=fixtures`.

## State Coverage

Every route exposes loading, empty, error, denied, stale and conflict states where applicable. Fixture
mode includes visible non-production indicators. Approval decisions do not complete optimistically.

## Responsive Behavior

Support 360 px mobile through wide desktop. Internal tables collapse to cards or horizontal scroll
only when needed. Former portal is mobile-first and avoids the dense internal sidebar.

## Accessibility

Use landmarks, skip link, visible focus, labelled controls, live status areas, semantic tables,
accessible upload controls, keyboard-operable filters/dialogs and non-colour-only statuses. Axe
automation and manual keyboard instructions are required evidence.

## Motion

Use CSS transitions with token durations. Motion is purposeful: drawer/dialog, route content,
journey progression, timeline new-event marking, status changes and expandable details. Reduced
motion removes movement, keeps focus and uses static markers.

## Storybook Coverage

Provide stories for shared components and page-level examples using fixtures. Storybook must not
require a live backend. If the full Storybook framework cannot be installed in this environment,
ship a static story harness and document the dependency gap.

## Tests

Unit/component tests cover status mapping, permissions, API problem details, idempotency keys,
conflict display, fixture mode, secure document flow, delivery timeline and reduced motion. Playwright
fixture-mode tests cover internal dashboard, case filtering, case workspace, approval conflict,
former journey, internal denial, documents, step-up, delivery, keyboard navigation, axe and reduced
motion.

## Performance Budgets

Employee portal initial JS target is <= 250 KiB gzip. Internal portal target is <= 350 KiB gzip.
Avoid chart dependencies, use server components by default, lazy-load heavy client islands and avoid
loading full histories.

## Rollout

Roll out as frontend-only routes behind fixture mode until backend contracts exist. Production API mode
shows honest unavailable states for missing endpoints.

## Rollback

Rollback is a frontend route/component revert. No database migration is involved. Fixture mode can be
disabled by removing `NEXT_PUBLIC_DATA_MODE=fixtures`.

## Independently Verifiable Milestones

1. Design foundation: CSS variables, shells, shared states and story harness.
2. Internal operations: dashboard, case list/workspace, tasks, approvals, exceptions.
3. Former portal: home, journey, tasks, documents, settlement, delivery, support.
4. Remaining internal modules: documents, deliveries, audit, settings.
5. Integration and hardening: API client, fixtures, tests, accessibility and performance review.

## Commands and Evidence Required

`pnpm format:check`, `pnpm lint`, `pnpm typecheck`, `pnpm test`, `pnpm build`, Storybook/static story
build, Playwright fixture suite, accessibility tests, `python tools/validate-blueprint.py`,
`python tools/anti-slop-check.py`, bundle output inspection, git status and final diff review.

## Definition of Done

Routes are navigable, fixture boundaries are visible and documented, shared components are typed and
tested, accessibility and reduced-motion behavior are verified, no direct provider URLs or secrets are
used, and missing backend contracts are explicitly listed.
