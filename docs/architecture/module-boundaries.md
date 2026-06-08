# Module Boundaries

- **Identity and access:** identity mapping, roles, grants, delegations and policy evaluation.
- **Organisations:** legal entities, departments, locations and settings.
- **Employees:** source records and immutable case snapshots.
- **Cases:** master case, status, participants, notes and closure criteria.
- **Workflow:** definitions, versions, stages, tasks, dependencies and SLA.
- **Approvals:** requests, steps, decisions and reversal.
- **Compliance:** requirements, evidence, exceptions, waivers and legal hold.
- **Documents:** templates, versions, files, release, access and acknowledgement.
- **Delivery:** orders, packages, shipments, events, attempts and proof.
- **Notifications:** templates, outbox, attempts and suppression.
- **Audit:** append-oriented material events.
- **Integrations:** HRMS, payroll, identity, asset, messaging, signing, scanning and courier.

Modules may use stable IDs and published contracts but must not reach into another module's repository
or database internals.
