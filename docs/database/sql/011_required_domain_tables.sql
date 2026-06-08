-- Additional tables required by the implementation-ready domain model.
-- These complement 010_core_schema.sql and use exact domain names expected by implementation tasks.

CREATE TABLE workflow.workflow_stages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  workflow_version_id uuid NOT NULL REFERENCES workflow.workflow_versions(id),
  stage_key text NOT NULL,
  name text NOT NULL,
  sequence_number integer NOT NULL CHECK (sequence_number > 0),
  activation_mode text NOT NULL DEFAULT 'DEPENDENCY'
    CHECK (activation_mode IN ('IMMEDIATE','DEPENDENCY','SCHEDULED','MANUAL')),
  completion_mode text NOT NULL DEFAULT 'ALL_REQUIRED_TASKS'
    CHECK (completion_mode IN ('ALL_REQUIRED_TASKS','ANY_REQUIRED_TASK','MANUAL')),
  due_offset_minutes integer,
  condition_expression jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (workflow_version_id, stage_key),
  UNIQUE (workflow_version_id, sequence_number)
);

CREATE TABLE workflow.tasks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  workflow_stage_id uuid NOT NULL REFERENCES workflow.workflow_stages(id),
  task_key text NOT NULL,
  title text NOT NULL,
  task_type text NOT NULL
    CHECK (task_type IN ('EMPLOYEE_SUBMISSION','DEPARTMENT_TASK','APPROVAL',
                         'DOCUMENT_GENERATION','NOTIFICATION','TIMER','INTEGRATION',
                         'COURIER_DISPATCH','MANUAL_VERIFICATION','CLOSURE_GATE')),
  assignment_rule jsonb NOT NULL,
  activation_condition jsonb NOT NULL DEFAULT '{}'::jsonb,
  evidence_requirement jsonb NOT NULL DEFAULT '{}'::jsonb,
  blocking boolean NOT NULL DEFAULT true,
  due_offset_minutes integer,
  retry_policy jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (workflow_stage_id, task_key)
);

ALTER TABLE workflow.task_instances
  ADD COLUMN IF NOT EXISTS workflow_task_id uuid REFERENCES workflow.tasks(id),
  ADD COLUMN IF NOT EXISTS workflow_stage_id uuid REFERENCES workflow.workflow_stages(id);

CREATE TABLE approval.approval_steps (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  approval_request_id uuid NOT NULL REFERENCES approval.approval_requests(id),
  step_number integer NOT NULL CHECK (step_number > 0),
  approver_type text NOT NULL
    CHECK (approver_type IN ('USER','ROLE','GROUP','RELATIONSHIP')),
  approver_reference text NOT NULL,
  required_permission citext NOT NULL REFERENCES iam.permissions(code),
  status text NOT NULL DEFAULT 'PENDING'
    CHECK (status IN ('PENDING','APPROVED','REJECTED','RETURNED','SKIPPED','EXPIRED')),
  due_at timestamptz,
  decided_by uuid REFERENCES iam.users(id),
  decided_at timestamptz,
  decision_reason text,
  row_version integer NOT NULL DEFAULT 1,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (approval_request_id, step_number)
);

ALTER TABLE approval.approval_decisions
  ADD COLUMN IF NOT EXISTS approval_step_id uuid REFERENCES approval.approval_steps(id);

CREATE TABLE compliance.compliance_requirements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  code citext NOT NULL,
  name text NOT NULL,
  description text NOT NULL,
  category text NOT NULL,
  evidence_schema jsonb NOT NULL DEFAULT '{}'::jsonb,
  waivable boolean NOT NULL DEFAULT false,
  default_blocking boolean NOT NULL DEFAULT true,
  retention_class text NOT NULL DEFAULT 'CASE_RECORD',
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (organisation_id, code)
);

CREATE TABLE compliance.case_requirements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  case_id uuid NOT NULL REFERENCES case_mgmt.separation_cases(id),
  compliance_requirement_id uuid NOT NULL REFERENCES compliance.compliance_requirements(id),
  source text NOT NULL CHECK (source IN ('WORKFLOW','POLICY','MANUAL')),
  status text NOT NULL DEFAULT 'PENDING'
    CHECK (status IN ('PENDING','IN_PROGRESS','SATISFIED','WAIVED','FAILED','CANCELLED')),
  owner_user_id uuid REFERENCES iam.users(id),
  due_at timestamptz,
  satisfied_at timestamptz,
  row_version integer NOT NULL DEFAULT 1,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (case_id, compliance_requirement_id)
);

CREATE TABLE compliance.evidence_records (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  case_id uuid NOT NULL REFERENCES case_mgmt.separation_cases(id),
  requirement_id uuid REFERENCES compliance.case_requirements(id),
  task_instance_id uuid REFERENCES workflow.task_instances(id),
  exception_id uuid REFERENCES compliance.exceptions(id),
  evidence_type text NOT NULL
    CHECK (evidence_type IN ('FILE','DECLARATION','SYSTEM_EVENT','APPROVAL','DELIVERY_PROOF',
                             'PAYMENT_REFERENCE','ASSET_RECEIPT','OTHER')),
  title text NOT NULL,
  description text,
  object_key text,
  object_version_id text,
  sha256 char(64),
  mime_type text,
  size_bytes bigint CHECK (size_bytes IS NULL OR size_bytes >= 0),
  source_system text,
  source_reference text,
  employee_visible boolean NOT NULL DEFAULT false,
  verification_status text NOT NULL DEFAULT 'UNVERIFIED'
    CHECK (verification_status IN ('UNVERIFIED','VERIFIED','REJECTED','SUPERSEDED')),
  verified_by uuid REFERENCES iam.users(id),
  verified_at timestamptz,
  created_by uuid REFERENCES iam.users(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (
    (evidence_type = 'FILE' AND object_key IS NOT NULL AND sha256 IS NOT NULL)
    OR evidence_type <> 'FILE'
  )
);

CREATE TABLE document.document_access_log (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  case_id uuid NOT NULL REFERENCES case_mgmt.separation_cases(id),
  document_id uuid NOT NULL REFERENCES document.documents(id),
  document_version_id uuid REFERENCES document.document_versions(id),
  copy_event_id uuid REFERENCES document.document_copy_events(id),
  actor_user_id uuid REFERENCES iam.users(id),
  actor_type text NOT NULL
    CHECK (actor_type IN ('INTERNAL','FORMER_EMPLOYEE','DELIVERY_PARTNER','SERVICE','SYSTEM')),
  action text NOT NULL
    CHECK (action IN ('LIST','METADATA_VIEW','PREVIEW','DOWNLOAD_REQUEST','PASSWORD_REVEAL',
                      'DOWNLOAD','PRINT','DISPATCH','REVOKE','DENIED')),
  decision text NOT NULL CHECK (decision IN ('ALLOWED','DENIED','ERROR')),
  reason_code text,
  request_id uuid,
  correlation_id uuid,
  ip_hash text,
  user_agent_hash text,
  occurred_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE platform.notifications_outbox (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  case_id uuid REFERENCES case_mgmt.separation_cases(id),
  notification_type text NOT NULL,
  channel text NOT NULL CHECK (channel IN ('EMAIL','SMS','IN_APP','WEBHOOK')),
  recipient_reference text NOT NULL,
  template_code text NOT NULL,
  template_version integer NOT NULL CHECK (template_version > 0),
  variables jsonb NOT NULL,
  classification text NOT NULL DEFAULT 'INTERNAL'
    CHECK (classification IN ('PUBLIC','INTERNAL','CONFIDENTIAL','RESTRICTED')),
  idempotency_key text NOT NULL,
  status text NOT NULL DEFAULT 'PENDING'
    CHECK (status IN ('PENDING','CLAIMED','SENT','FAILED','SUPPRESSED','DEAD_LETTER')),
  available_at timestamptz NOT NULL DEFAULT now(),
  claimed_by text,
  claim_expires_at timestamptz,
  attempt_count integer NOT NULL DEFAULT 0,
  last_error text,
  provider_message_id text,
  sent_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (organisation_id, channel, idempotency_key)
);

CREATE TABLE iam.identity_grants (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  user_id uuid NOT NULL REFERENCES iam.users(id),
  grant_type text NOT NULL
    CHECK (grant_type IN ('ROLE','PERMISSION','RESOURCE','BREAK_GLASS','SERVICE_SCOPE')),
  role_id uuid REFERENCES iam.roles(id),
  permission_code citext REFERENCES iam.permissions(code),
  resource_type text,
  resource_id uuid,
  conditions jsonb NOT NULL DEFAULT '{}'::jsonb,
  reason text NOT NULL,
  granted_by uuid NOT NULL REFERENCES iam.users(id),
  valid_from timestamptz NOT NULL DEFAULT now(),
  valid_until timestamptz NOT NULL,
  revoked_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (valid_until > valid_from),
  CHECK (
    role_id IS NOT NULL
    OR permission_code IS NOT NULL
    OR resource_id IS NOT NULL
  )
);

CREATE TABLE iam.delegations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  delegator_user_id uuid NOT NULL REFERENCES iam.users(id),
  delegate_user_id uuid NOT NULL REFERENCES iam.users(id),
  permission_code citext NOT NULL REFERENCES iam.permissions(code),
  resource_type text,
  resource_id uuid,
  reason text NOT NULL,
  valid_from timestamptz NOT NULL,
  valid_until timestamptz NOT NULL,
  accepted_at timestamptz,
  revoked_at timestamptz,
  created_by uuid NOT NULL REFERENCES iam.users(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (delegator_user_id <> delegate_user_id),
  CHECK (valid_until > valid_from)
);

CREATE INDEX ix_workflow_stages_version_sequence
  ON workflow.workflow_stages (organisation_id, workflow_version_id, sequence_number);

CREATE INDEX ix_tasks_stage
  ON workflow.tasks (organisation_id, workflow_stage_id);

CREATE INDEX ix_approval_steps_pending
  ON approval.approval_steps (organisation_id, status, due_at)
  WHERE status = 'PENDING';

CREATE INDEX ix_case_requirements_open
  ON compliance.case_requirements (organisation_id, status, due_at)
  WHERE status IN ('PENDING','IN_PROGRESS','FAILED');

CREATE INDEX ix_evidence_case_time
  ON compliance.evidence_records (organisation_id, case_id, created_at DESC);

CREATE INDEX ix_document_access_case_time
  ON document.document_access_log (organisation_id, case_id, occurred_at DESC);

CREATE INDEX ix_notifications_claim
  ON platform.notifications_outbox (status, available_at, created_at)
  WHERE status IN ('PENDING','FAILED');

CREATE INDEX ix_identity_grants_active
  ON iam.identity_grants (organisation_id, user_id, valid_until)
  WHERE revoked_at IS NULL;

CREATE INDEX ix_delegations_active
  ON iam.delegations (organisation_id, delegate_user_id, valid_until)
  WHERE revoked_at IS NULL;
