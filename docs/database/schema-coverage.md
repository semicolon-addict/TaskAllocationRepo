# Schema Coverage

The SQL files under `docs/database/sql` define the complete implementation foundation.

| Requested domain | Tables |
|---|---|
| Organisation | `org.organisations`, `org.departments`, `org.locations`, `org.legal_entities` |
| Employees | `employee.employees`, `employee.employment_records`, `case_mgmt.employment_snapshots` |
| Workflow | `workflow.workflow_definitions`, `workflow.workflow_versions`, `workflow.workflow_stages`, `workflow.tasks`, `workflow.workflow_instances`, `workflow.task_instances`, dependencies/history |
| Approval | `approval.approval_requests`, `approval.approval_steps`, `approval.approval_decisions` |
| Compliance | `compliance.compliance_requirements`, `case_requirements`, `evidence_records`, `exceptions`, `waivers` |
| Documents | `document.documents`, `document_versions`, `document_templates`, copies, downloads and `document_access_log` |
| Delivery | `delivery.delivery_orders`, `shipments`, `shipment_events`, attempts and proof |
| Notifications | `platform.notifications_outbox` |
| Audit | `audit.audit_events` |
| Identity | users, identities, roles, permissions, `identity_grants`, `delegations` |
| Reliability | `platform.idempotency_keys`, `outbox_events`, `durable_jobs`, `dead_letter_jobs`, scheduler heartbeat |
| Integrations | `integration.courier_webhook_inbox` |

Every tenant-owned row carries `organisation_id`. The only intentionally global table is the
permission-code catalogue, whose identifiers are application-wide.
