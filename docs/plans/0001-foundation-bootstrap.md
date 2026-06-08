# 0001 Foundation Bootstrap

## 1. Goal

Turn the ClosureOS Production Blueprint v2 into a runnable foundation for the first vertical slice:
an authorised HR officer creates a voluntary separation case, the system captures an immutable
employment snapshot, starts the published workflow version, creates initial tasks, audit and outbox
records in one PostgreSQL transaction, and proves former-employee and manager access controls.

## 2. User-visible outcome

HR can create and view a voluntary separation case, a manager can decide one approval, and the former
employee can authenticate through the separate former-employee realm and read only their own case.
Unauthorised, cross-tenant and guessed-object access is denied without disclosing object existence.

## 3. Current repository condition

The repository is a documentation-first implementation blueprint with API, worker, UI, contract, SQL,
RLS, Keycloak, CI and test scaffolds. Git was initialised locally on
`bootstrap/closureos-foundation`. The detailed SQL under `docs/database/sql` is the most complete schema
source; `docs/database/schema-outline.sql` is only a conceptual outline. No Alembic executable migration
source exists yet.

Local validation on 2026-06-05 found:

- `python tools/anti-slop-check.py` passes after excluding generated dependency/build/cache
  folders from repository-source scans.
- `python tools/validate-blueprint.py` passes after using UTF-8 reads and excluding generated
  folders from repository-source scans.
- Python syntax compilation passes for `apps`, `packages`, `tests` and `scripts`.
- Ruff passes for API, worker and Python unit/contract/security tests.
- API unit tests pass when run with `PYTHONPATH=apps/api`.
- Worker and security unit tests pass after installing declared test dependencies.
- Contract tests pass when `packages/contracts/python` and `apps/worker` are on `PYTHONPATH`.
- Strict mypy passes for API and worker when run per app with explicit package bases.
- PostgreSQL SQL files parse with `pglast`.
- Keycloak realm JSON, job registry JSON and design token JSON parse.
- GitHub Actions YAML parses.
- Frontend lint, typecheck and production build pass after `pnpm install --no-frozen-lockfile`.
- `pnpm format:check` fails on four existing files.
- `pnpm test` fails because frontend coverage thresholds are not met.
- PostgreSQL integration tests are present but skipped locally because `CLOSUREOS_TEST_DATABASE_URL`
  is not configured and Docker Desktop is not running.

## 4. Applicable rules and skills

Root `AGENTS.md`, `RULES.md`, `PLANS.md`, nested `apps/api/AGENTS.md`, `apps/web/AGENTS.md`,
`apps/worker/AGENTS.md`, `packages/ui/AGENTS.md` and `tests/AGENTS.md` apply.

Skills used for this plan and follow-on work:

- `repository-intelligence`
- `execution-plan-authoring`
- `architecture-review-gate`
- `database-migration-review`
- `access-control-review`
- `document-security-review`
- `courier-integration-review`
- `api-contract-review`
- `design-system-enforcer`
- `test-generation`
- `maintainability-quality-gate`

## 5. Included scope

- Establish executable migration ownership.
- Fix validation and CI command gaps required for reliable bootstrap.
- Implement only the foundation modules needed for voluntary case creation, workflow start, manager
  approval, audit/outbox and own-case former-employee read.
- Add API contracts, domain policy, persistence adapters and tests for the slice.
- Preserve provider contracts without implementing finance, PDF generation or courier execution.

## 6. Excluded scope

- Full HRMS, payroll calculation, settlement execution and finance workflows.
- PDF rendering, signing, protected-copy generation and courier order execution.
- Native mobile apps, arbitrary workflow scripting, AI decisions and production cloud deployment.
- Broad module skeletons with placeholder production paths.

## 7. Assumptions

- PostgreSQL remains the only system of record.
- Keycloak realms are accepted as local/development identity templates.
- The detailed SQL specs become the migration input until Alembic revisions are created and verified.
- Synthetic seed data is sufficient for automated tests.
- Provider production activation is blocked until procurement, security, privacy and legal approval.

## 8. Unresolved owner decisions

- Business owner: exact HR retention exceptions by document type.
- Identity/platform owner: enterprise IdP metadata and production Keycloak client settings.
- HR/legal owner: approved signatories and signing templates.
- Procurement/security/legal owners: production courier accounts and webhook controls.
- Finance/payroll owner: payroll field mapping, batch cadence and signed import governance.
- Operations owner: on-call roster, support contacts and escalation ownership.
- Engineering owner: final decision that Alembic revisions are the executable migration source and
  SQL docs are validation specs.

## 9. Architecture and runtime sequence

1. API validates token signature, issuer, audience, expiry, not-before, token ID, subject,
   organisation, principal type and roles.
2. API maps token subject to `iam.user_identities` and derives the local tenant/user context.
3. Case command verifies permission, relationship, employee state and idempotency key.
4. One PostgreSQL transaction captures immutable employment snapshot, inserts case, workflow
   instance, initial task instances, audit event and outbox events.
5. External notifications are dispatched only by workers after commit.
6. Former employee access uses the former realm and a local employee identity mapping.
7. Manager approval verifies assignment/permission, expected row version and state transition, then
   appends decision, updates task/workflow state, audit and outbox in one transaction.

## 10. Module ownership

- `identity_access`: claims validation, local identity mapping, principal context and policy inputs.
- `organisations`: tenant, legal entity, department and location references.
- `employees`: source employee read model and immutable case snapshot command.
- `cases`: separation case aggregate, status transitions and case queries.
- `workflow`: published workflow version selection, instance and task creation.
- `approvals`: approval request, step and decision rules.
- `audit`: append-only material event creation.
- `platform_jobs`: idempotency, outbox and durable job enqueue contracts.
- `apps/api`: thin HTTP routes and OpenAPI wiring only.
- `apps/worker`: post-commit processing, retries and scheduler foundation.
- `packages/contracts`: shared stable enums and provider-facing contracts.
- `packages/ui` and `apps/web`: design-token-based shell and slice screens after API behavior exists.

## 11. Database and migration impact

Create Alembic revisions from the ordered SQL files and make zero-to-head execution the required
source of truth. Keep the blueprint SQL as documented migration specifications and add schema
validation that compares the Alembic-created database with required tables, RLS, policies, triggers,
constraints and indexes.

Before slice implementation, resolve tenant-consistency constraints for foreign keys that reference
tenant-owned rows, add explicit canonical courier status constraints or document why the contract enum
is enforced elsewhere, and clarify `schema-outline.sql` as non-authoritative.

## 12. Authentication and authorization impact

Authorization must combine organisation, role permission, object relationship, field visibility,
temporary grant/delegation, identity state and resource state. API policy and PostgreSQL RLS are both
required. The slice must include negative tests for cross-tenant, guessed-object, wrong former
employee, wrong manager, disabled identity and stale row-version paths.

## 13. Failure modes

- Duplicate case-create command with same idempotency key.
- Same idempotency key with different request hash.
- Employee missing, archived or not mapped to the tenant.
- No published workflow version for the case type/date.
- Concurrent manager decision with stale row version.
- Audit/outbox insert failure inside transaction.
- Worker failure after business commit.
- Token subject exists but does not map to the asserted organisation.
- RLS context missing or malformed.

## 14. Retry and idempotency behaviour

Commands that create or decide state require an idempotency key scoped to organisation, actor and
command. Request hashes must be stored and compared. Replays with the same hash return the stored
response summary. Replays with a different hash return conflict. Worker jobs use deterministic
idempotency keys and bounded exponential backoff with jitter.

## 15. Compensation and reconciliation

The first slice has no external irreversible provider effect. If notification dispatch fails, the
case and approval remain committed and the outbox/durable job moves through retry or dead-letter.
Operator retry creates new attempts without mutating audit history. Later provider-facing slices must
follow the existing compensation matrices.

## 16. Observability

Emit request IDs, correlation IDs, authenticated principal class, tenant, command type, aggregate ID,
idempotency outcome, transaction success/failure, outbox count and policy denial reason class without
logging secrets or restricted personal fields. Worker metrics must include claim count, lease expiry,
attempts, retry class, dead-letter count and scheduler heartbeat state.

## 17. Test strategy

- Unit: pure state transitions, policy decisions, idempotency hashing and workflow selection.
- API contract: case create/read and approval decide response/error/idempotency semantics.
- PostgreSQL integration: zero-to-head migrations, seed install, constraints, RLS, immutable
  snapshots, append-only audit and outbox transaction boundaries.
- Authorization: internal cross-tenant denial, former own-case access, guessed-case denial, wrong
  manager denial, service tenant isolation and disabled identity denial.
- E2E: HR creates voluntary case, manager approves one task and former employee reads own case.
- UI/accessibility: loading, empty, error, denied, stale and mobile states for implemented screens.

## 18. CI impact

CI must use deterministic installs. Track `pnpm-lock.yaml` and switch frontend install to
`pnpm install --frozen-lockfile`. Split Python checks by app/package import context or package the
API/worker so their top-level `app` packages do not collide. Fix the Windows validator encoding
issue and the frontend coverage/format failures before declaring CI executable.

## 19. Security and privacy impact

The first slice handles employment and case metadata. Do not log personal email, phone, salary,
address, document contents, provider payloads or token material. Denials must not reveal inaccessible
object existence. Former-employee reads must return only employee-visible fields. All material
commands create audit records in the same transaction.

## 20. Rollout

Run locally and in CI against disposable PostgreSQL first. Gate the vertical slice behind
environment-level configuration until migrations, RLS and negative tests pass. Do not enable finance,
document protection or courier execution routes until separate plans are approved.

## 21. Rollback or forward recovery

Before production, prefer forward-only recovery. Since this is initial bootstrap, a failed local or CI
database can be dropped and recreated from zero-to-head migrations. Once data exists, use expand,
migrate, contract revisions and compensating commands instead of destructive rollback.

## 22. Independently verifiable milestones

1. Validation and CI commands are deterministic and documented.
2. Alembic zero-to-head creates the blueprint schema and forced RLS.
3. Seed data installs into PostgreSQL.
4. RLS negative tests pass for tenant, former employee and service-account isolation.
5. Case creation transaction commits snapshot, case, workflow, tasks, audit and outbox.
6. Manager approval updates state and appends audit/outbox.
7. Thin API routes expose the slice with contract tests.
8. Minimal web screens use design tokens and support required states.

## 23. Commands required for completion

```powershell
python scripts\validate-blueprint.py
python scripts\anti-slop-check.py
python -m compileall apps packages tests scripts
python -m ruff check apps\api apps\worker tests\unit tests\contract tests\security
$env:MYPYPATH='apps/api'; python -m mypy --explicit-package-bases apps\api\app
$env:MYPYPATH='apps/worker'; python -m mypy --explicit-package-bases apps\worker\app
$env:PYTHONPATH='apps/api'; python -m pytest tests\unit\api
$env:PYTHONPATH='apps/worker'; python -m pytest tests\unit\worker tests\security
$env:PYTHONPATH='packages/contracts/python;apps/worker'; python -m pytest tests\unit\contracts tests\contract
$env:CLOSUREOS_TEST_DATABASE_URL='<postgres url>'; python -m pytest tests\integration -v
pnpm install --frozen-lockfile
pnpm format:check
pnpm lint
pnpm typecheck
pnpm test
pnpm build
pnpm exec playwright test --list
```

## 24. Definition of done

- The two plan documents exist and findings are triaged.
- Validation commands run deterministically or have documented unavailable prerequisites.
- Migration source-of-truth is decided and executable from an empty PostgreSQL database.
- First vertical slice passes unit, contract, PostgreSQL integration, RLS, API and E2E tests.
- Audit and outbox records commit with business state.
- No secrets, generated reference images, local caches, build output or runtime artifacts are staged.
- Final diff review shows no placeholder production paths, duplicate DTOs/enums, arbitrary UI tokens
  or broad implementation beyond this slice.
