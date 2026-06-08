ALTER TABLE delivery.shipments
  ADD COLUMN IF NOT EXISTS updated_at timestamptz NOT NULL DEFAULT now();

CREATE INDEX ix_cases_queue
  ON case_mgmt.separation_cases (organisation_id, status, case_owner_user_id, updated_at DESC)
  WHERE status NOT IN ('ARCHIVED','CANCELLED');

CREATE INDEX ix_cases_employee
  ON case_mgmt.separation_cases (organisation_id, employee_id, created_at DESC);

CREATE INDEX ix_tasks_assigned_due
  ON workflow.task_instances (organisation_id, assigned_user_id, status, due_at)
  WHERE status IN ('READY','IN_PROGRESS','WAITING','SUBMITTED','RETURNED');

CREATE INDEX ix_tasks_group_due
  ON workflow.task_instances (organisation_id, assigned_group_code, status, due_at)
  WHERE assigned_group_code IS NOT NULL
    AND status IN ('READY','IN_PROGRESS','WAITING','SUBMITTED','RETURNED');

CREATE INDEX ix_exceptions_open
  ON compliance.exceptions (organisation_id, severity, due_at)
  WHERE status IN ('OPEN','IN_REMEDIATION');

CREATE INDEX ix_document_versions_lookup
  ON document.document_versions (organisation_id, document_id, version_number DESC);

CREATE INDEX ix_shipments_active
  ON delivery.shipments (organisation_id, canonical_status, updated_at)
  WHERE canonical_status NOT IN ('DELIVERED','RETURNED_TO_ORIGIN','CANCELLED');

CREATE INDEX ix_shipment_events_timeline
  ON delivery.shipment_events (shipment_id, event_time DESC, received_at DESC);

CREATE INDEX ix_webhook_inbox_pending
  ON integration.courier_webhook_inbox (processing_status, received_at)
  WHERE processing_status IN ('RECEIVED','FAILED');

CREATE INDEX ix_audit_case_time
  ON audit.audit_events (organisation_id, case_id, occurred_at DESC)
  WHERE case_id IS NOT NULL;

CREATE INDEX ix_outbox_claim
  ON platform.outbox_events (status, available_at, created_at)
  WHERE status IN ('PENDING','FAILED');

CREATE INDEX ix_jobs_claim
  ON platform.durable_jobs (status, priority DESC, available_at, created_at)
  WHERE status IN ('READY','RETRY_WAIT');

CREATE INDEX ix_jobs_expired_lease
  ON platform.durable_jobs (lease_expires_at)
  WHERE status = 'RUNNING';
