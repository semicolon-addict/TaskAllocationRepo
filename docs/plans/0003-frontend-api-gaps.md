# Frontend API Gaps for ClosureOS Website

Every item below is required by the website but is not currently implemented as a live backend
contract. Screens using these capabilities must run only in explicit `NEXT_PUBLIC_DATA_MODE=fixtures`
until the contract exists.

## Session and Portal Context

- Current session principal with portal type, organisation, display name, permissions and accessible
  case context.
- Login discovery endpoint that accepts a registered email and returns only the next identity-provider
  redirect/session route allowed for that principal. It must not reveal whether unrelated guessed
  emails exist.
- Identity-provider redirect metadata for internal, internal role-based and former-employee login.
- Session expiry and maintenance status contract.
- Role/capability discovery for internal ERP navigation, including HR, manager, finance, auditor and
  technical-administrator visibility.

## Internal Dashboard

- Operations metrics: open cases, overdue tasks, pending approvals, blocking exceptions, document
  actions, active deliveries, failed automation and upcoming deadlines.
- Recent activity feed.
- Department workload summary.
- Failed automation list with retry/escalation metadata.

## Cases

- Cursor-paginated case list with search, filters, sorting, stale markers and field-level visibility.
- Case workspace aggregate: summary header, stage, SLA, blockers, owner, task counts, tab availability
  and permission restrictions.
- Case activity timeline and audit summary.
- Case quick-action capability discovery.

## Tasks

- Personal/team task queues with status filters, assignment, due dates, evidence counts and blockers.
- Task detail, evidence upload, submit, return and reassignment commands.
- Employee-visible task forms and server validation errors.

## Approvals

- Approval queue and approval detail with evidence, steps, previous decisions and row version.
- Return/reject reason policy metadata.
- Conflict refresh endpoint or updated approval detail response.

## Exceptions

- Exception list/detail with severity, type, owner, employee visibility, financial impact visibility,
  evidence, escalation, waiver and resolution history.
- Resolve, waive, escalate and evidence commands.

## Documents

- Internal document list/detail with template version, document version, generation, approval, signing,
  release, protected-copy and download history.
- Former-employee released document list with expiry, revoked/superseded states and acknowledgements.
- Step-up initiation, protected-copy request, password reveal and download token contracts.

## Settlement

- Employee-visible settlement state, calculation date, line items, permitted net amount, payment state
  and support/dispute action.
- Internal settlement tab contract with field visibility rules.

## Delivery

- Delivery order and tracking detail with canonical status, attempts, proof, reconciliation and address
  issue states.
- Employee-safe delivery tracking contract.
- Internal provider raw status visibility flag.

## Audit

- Cursor-paginated audit feed with filters, actor, action, resource, previous/new summary, reason,
  source and correlation ID.
- Secure export capability discovery and command.

## Settings and Support

- Organisation settings summary.
- Role-assignment capability discovery and command contracts, including manager team-scoped
  assignment, administrator organisation role changes, row version, mandatory reason, audit event and
  idempotency semantics.
- Support/message thread list and create-message command.
- Former-employee profile update and contact verification contracts.

## Contract Rules Required

- All list endpoints need cursor pagination and server-side filters.
- Denied or guessed objects must not reveal existence.
- Commands need idempotency where material.
- Approval/document/release/delivery commands need row-version or conflict semantics.
- Provider payloads and object-storage URLs must not be exposed to the browser.
