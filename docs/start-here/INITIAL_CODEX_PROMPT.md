# Initial Codex Prompt

```text
Read AGENTS.md, RULES.md, PLANS.md, VERSION_2_REMEDIATION_REPORT.md and all nested instructions.
Inspect the full ClosureOS blueprint before changing code.

Use $repository-intelligence, $execution-plan-authoring and $maintainability-quality-gate.

First, validate:
- all SQL migrations and role-class RLS policies;
- the job registry, retries, dead-letter and scheduler contracts;
- Keycloak realm templates and required claims;
- courier/signature/settlement adapter contracts;
- document pipeline and protected-copy policy;
- frontend tokens, components and reduced-motion rules;
- tests and GitHub Actions.

Create docs/plans/0001-repository-bootstrap.md following PLANS.md. Report contradictions or unsafe
assumptions before implementation.

Then implement only Phase 1 foundation in small vertical changes. Do not build the full product.
Every change must:
- reuse existing contracts and avoid duplicate abstractions;
- pass the maintainability anti-slop gate;
- use real PostgreSQL integration tests;
- preserve tenant, object and field authorization;
- include audit/outbox behaviour where applicable;
- run format, lint, type, unit, integration, migration and build checks;
- state anything not verified.

Do not commit reference images, ZIP archives, local skill installations, secrets, caches or test
artifacts. Keep repository-owned .agents/skills, AGENTS.md, rules, product, architecture, database,
design and test documents tracked.
```
