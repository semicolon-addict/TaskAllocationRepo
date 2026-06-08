-- Core schema. Text status columns use CHECK constraints rather than PostgreSQL enums so migrations
-- remain easier to evolve.

CREATE TABLE org.organisations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code citext NOT NULL UNIQUE,
  name text NOT NULL,
  status text NOT NULL DEFAULT 'ACTIVE'
    CHECK (status IN ('ACTIVE','SUSPENDED','CLOSED')),
  default_timezone text NOT NULL DEFAULT 'Asia/Kolkata',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE org.legal_entities (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  code citext NOT NULL,
  name text NOT NULL,
  country_code char(2) NOT NULL DEFAULT 'IN',
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (organisation_id, code)
);

CREATE TABLE org.departments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  parent_department_id uuid REFERENCES org.departments(id),
  code citext NOT NULL,
  name text NOT NULL,
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (organisation_id, code)
);

CREATE TABLE org.locations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  code citext NOT NULL,
  name text NOT NULL,
  timezone text NOT NULL DEFAULT 'Asia/Kolkata',
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (organisation_id, code)
);

CREATE TABLE iam.users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  display_name text NOT NULL,
  primary_email citext,
  status text NOT NULL DEFAULT 'ACTIVE'
    CHECK (status IN ('INVITED','ACTIVE','SUSPENDED','DISABLED')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE iam.user_identities (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  user_id uuid NOT NULL REFERENCES iam.users(id),
  realm text NOT NULL CHECK (realm IN ('INTERNAL','FORMER_EMPLOYEE','DELIVERY_PARTNER','SERVICE')),
  issuer text NOT NULL,
  subject text NOT NULL,
  verified_at timestamptz,
  disabled_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (issuer, subject)
);

CREATE TABLE iam.roles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  code citext NOT NULL,
  name text NOT NULL,
  system_role boolean NOT NULL DEFAULT false,
  UNIQUE (organisation_id, code)
);

CREATE TABLE iam.permissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code citext NOT NULL UNIQUE,
  description text NOT NULL
);

CREATE TABLE iam.role_permissions (
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  role_id uuid NOT NULL REFERENCES iam.roles(id),
  permission_id uuid NOT NULL REFERENCES iam.permissions(id),
  PRIMARY KEY (role_id, permission_id)
);

CREATE TABLE iam.user_role_assignments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  user_id uuid NOT NULL REFERENCES iam.users(id),
  role_id uuid NOT NULL REFERENCES iam.roles(id),
  legal_entity_id uuid REFERENCES org.legal_entities(id),
  department_id uuid REFERENCES org.departments(id),
  valid_from timestamptz NOT NULL DEFAULT now(),
  valid_until timestamptz,
  granted_by uuid REFERENCES iam.users(id),
  revoked_at timestamptz,
  CHECK (valid_until IS NULL OR valid_until > valid_from)
);

CREATE TABLE iam.user_access_grants (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  user_id uuid NOT NULL REFERENCES iam.users(id),
  resource_type text NOT NULL,
  resource_id uuid NOT NULL,
  permission_code citext NOT NULL REFERENCES iam.permissions(code),
  reason text NOT NULL,
  granted_by uuid NOT NULL REFERENCES iam.users(id),
  valid_from timestamptz NOT NULL DEFAULT now(),
  valid_until timestamptz NOT NULL,
  revoked_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (valid_until > valid_from)
);

CREATE TABLE employee.employees (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  linked_user_id uuid REFERENCES iam.users(id),
  employee_number citext NOT NULL,
  legal_entity_id uuid NOT NULL REFERENCES org.legal_entities(id),
  department_id uuid REFERENCES org.departments(id),
  location_id uuid REFERENCES org.locations(id),
  manager_employee_id uuid REFERENCES employee.employees(id),
  full_name text NOT NULL,
  personal_email citext,
  personal_phone text,
  status text NOT NULL DEFAULT 'ACTIVE'
    CHECK (status IN ('ACTIVE','NOTICE','EXITED','ARCHIVED')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (organisation_id, employee_number)
);

CREATE TABLE employee.employment_records (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  employee_id uuid NOT NULL REFERENCES employee.employees(id),
  designation text NOT NULL,
  employment_type text NOT NULL,
  joining_date date NOT NULL,
  employment_end_date date,
  payroll_reference text,
  source_system text,
  source_version text,
  valid_from date NOT NULL,
  valid_to date,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (valid_to IS NULL OR valid_to >= valid_from)
);

CREATE TABLE case_mgmt.employment_snapshots (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  employee_id uuid NOT NULL REFERENCES employee.employees(id),
  supersedes_snapshot_id uuid REFERENCES case_mgmt.employment_snapshots(id),
  schema_version integer NOT NULL DEFAULT 1 CHECK (schema_version > 0),
  employee_number text NOT NULL,
  full_name text NOT NULL,
  designation text NOT NULL,
  employment_type text NOT NULL,
  legal_entity_id uuid NOT NULL,
  department_id uuid,
  location_id uuid,
  manager_employee_id uuid,
  joining_date date NOT NULL,
  personal_email citext,
  personal_phone text,
  policy_references jsonb NOT NULL DEFAULT '[]'::jsonb,
  canonical_payload jsonb NOT NULL,
  source_hash char(64) NOT NULL,
  captured_from text NOT NULL,
  captured_at timestamptz NOT NULL DEFAULT now(),
  captured_by uuid REFERENCES iam.users(id),
  correction_reason text,
  UNIQUE (organisation_id, id)
);

CREATE TABLE case_mgmt.separation_cases (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  case_number citext NOT NULL,
  employee_id uuid NOT NULL REFERENCES employee.employees(id),
  employment_snapshot_id uuid NOT NULL REFERENCES case_mgmt.employment_snapshots(id),
  separation_type text NOT NULL
    CHECK (separation_type IN ('VOLUNTARY','CONTRACT_END','RETIREMENT','INTERNSHIP_END',
                               'EMPLOYER_INITIATED','IMMEDIATE_TERMINATION')),
  separation_reason_code text,
  last_working_date date NOT NULL,
  status text NOT NULL DEFAULT 'DRAFT'
    CHECK (status IN ('DRAFT','SCHEDULED','ACTIVE','WAITING_ON_EMPLOYEE','IN_CLEARANCE',
                      'EXCEPTION_RAISED','FINAL_REVIEW','DOCUMENTS_PENDING','SETTLEMENT_PENDING',
                      'READY_FOR_CLOSURE','CLOSED','ARCHIVED','CANCELLED')),
  classification text NOT NULL DEFAULT 'CONFIDENTIAL'
    CHECK (classification IN ('INTERNAL','CONFIDENTIAL','RESTRICTED')),
  case_owner_user_id uuid REFERENCES iam.users(id),
  row_version integer NOT NULL DEFAULT 1 CHECK (row_version > 0),
  opened_at timestamptz,
  closed_at timestamptz,
  archived_at timestamptz,
  created_by uuid NOT NULL REFERENCES iam.users(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (organisation_id, case_number)
);

CREATE TABLE case_mgmt.case_participants (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  case_id uuid NOT NULL REFERENCES case_mgmt.separation_cases(id),
  user_id uuid NOT NULL REFERENCES iam.users(id),
  relationship text NOT NULL
    CHECK (relationship IN ('EMPLOYEE','MANAGER','CASE_OFFICER','APPROVER','OBSERVER')),
  valid_from timestamptz NOT NULL DEFAULT now(),
  valid_until timestamptz,
  UNIQUE (case_id, user_id, relationship)
);

CREATE TABLE case_mgmt.case_status_history (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  case_id uuid NOT NULL REFERENCES case_mgmt.separation_cases(id),
  from_status text,
  to_status text NOT NULL,
  reason text,
  actor_user_id uuid REFERENCES iam.users(id),
  occurred_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE workflow.workflow_definitions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  code citext NOT NULL,
  name text NOT NULL,
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (organisation_id, code)
);

CREATE TABLE workflow.workflow_versions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  workflow_definition_id uuid NOT NULL REFERENCES workflow.workflow_definitions(id),
  version_number integer NOT NULL CHECK (version_number > 0),
  definition jsonb NOT NULL,
  definition_hash char(64) NOT NULL,
  status text NOT NULL CHECK (status IN ('DRAFT','PUBLISHED','RETIRED')),
  published_at timestamptz,
  created_by uuid NOT NULL REFERENCES iam.users(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (workflow_definition_id, version_number)
);

CREATE TABLE workflow.workflow_instances (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  case_id uuid NOT NULL UNIQUE REFERENCES case_mgmt.separation_cases(id),
  workflow_version_id uuid NOT NULL REFERENCES workflow.workflow_versions(id),
  status text NOT NULL DEFAULT 'ACTIVE'
    CHECK (status IN ('ACTIVE','PAUSED','COMPLETED','CANCELLED','FAILED')),
  definition_snapshot jsonb NOT NULL,
  started_at timestamptz NOT NULL DEFAULT now(),
  completed_at timestamptz
);

CREATE TABLE workflow.task_instances (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  case_id uuid NOT NULL REFERENCES case_mgmt.separation_cases(id),
  workflow_instance_id uuid NOT NULL REFERENCES workflow.workflow_instances(id),
  task_key text NOT NULL,
  task_type text NOT NULL
    CHECK (task_type IN ('EMPLOYEE_SUBMISSION','DEPARTMENT_TASK','APPROVAL','DOCUMENT_GENERATION',
                         'NOTIFICATION','TIMER','INTEGRATION','COURIER_DISPATCH',
                         'MANUAL_VERIFICATION','CLOSURE_GATE')),
  title text NOT NULL,
  status text NOT NULL DEFAULT 'NOT_STARTED'
    CHECK (status IN ('NOT_STARTED','READY','IN_PROGRESS','WAITING','SUBMITTED','APPROVED',
                      'REJECTED','RETURNED','WAIVED','EXPIRED','CANCELLED')),
  assigned_group_code text,
  assigned_user_id uuid REFERENCES iam.users(id),
  blocking boolean NOT NULL DEFAULT true,
  evidence_requirement jsonb NOT NULL DEFAULT '{}'::jsonb,
  due_at timestamptz,
  activated_at timestamptz,
  completed_at timestamptz,
  row_version integer NOT NULL DEFAULT 1,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (workflow_instance_id, task_key)
);

CREATE TABLE workflow.task_dependencies (
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  task_id uuid NOT NULL REFERENCES workflow.task_instances(id),
  depends_on_task_id uuid NOT NULL REFERENCES workflow.task_instances(id),
  dependency_type text NOT NULL DEFAULT 'MANDATORY'
    CHECK (dependency_type IN ('MANDATORY','OPTIONAL','FAILURE')),
  PRIMARY KEY (task_id, depends_on_task_id),
  CHECK (task_id <> depends_on_task_id)
);

CREATE TABLE workflow.task_status_history (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  task_id uuid NOT NULL REFERENCES workflow.task_instances(id),
  from_status text,
  to_status text NOT NULL,
  reason text,
  actor_user_id uuid REFERENCES iam.users(id),
  occurred_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE approval.approval_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  case_id uuid NOT NULL REFERENCES case_mgmt.separation_cases(id),
  task_id uuid REFERENCES workflow.task_instances(id),
  subject_type text NOT NULL,
  subject_id uuid NOT NULL,
  status text NOT NULL DEFAULT 'PENDING'
    CHECK (status IN ('PENDING','APPROVED','REJECTED','RETURNED','CANCELLED','EXPIRED')),
  required_permission citext NOT NULL,
  evidence_snapshot jsonb NOT NULL DEFAULT '{}'::jsonb,
  requested_by uuid NOT NULL REFERENCES iam.users(id),
  requested_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz,
  row_version integer NOT NULL DEFAULT 1
);

CREATE TABLE approval.approval_decisions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  approval_request_id uuid NOT NULL REFERENCES approval.approval_requests(id),
  decision text NOT NULL CHECK (decision IN ('APPROVED','REJECTED','RETURNED','ABSTAINED','CANCELLED')),
  reason text,
  decided_by uuid NOT NULL REFERENCES iam.users(id),
  decided_at timestamptz NOT NULL DEFAULT now(),
  idempotency_key text NOT NULL,
  UNIQUE (organisation_id, idempotency_key)
);

CREATE TABLE compliance.exceptions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  case_id uuid NOT NULL REFERENCES case_mgmt.separation_cases(id),
  exception_type text NOT NULL,
  severity text NOT NULL CHECK (severity IN ('LOW','MEDIUM','HIGH','CRITICAL')),
  status text NOT NULL DEFAULT 'OPEN'
    CHECK (status IN ('OPEN','IN_REMEDIATION','RESOLVED','WAIVED','CANCELLED')),
  owner_user_id uuid REFERENCES iam.users(id),
  employee_visible boolean NOT NULL DEFAULT false,
  financial_impact numeric(18,2),
  currency char(3),
  description text NOT NULL,
  required_resolution text NOT NULL,
  due_at timestamptz,
  resolved_at timestamptz,
  created_by uuid NOT NULL REFERENCES iam.users(id),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE compliance.waivers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  case_id uuid NOT NULL REFERENCES case_mgmt.separation_cases(id),
  requirement_code text NOT NULL,
  scope_type text NOT NULL,
  scope_id uuid NOT NULL,
  reason text NOT NULL,
  evidence jsonb NOT NULL DEFAULT '{}'::jsonb,
  approved_by uuid NOT NULL REFERENCES iam.users(id),
  approved_at timestamptz NOT NULL DEFAULT now(),
  revoked_at timestamptz
);

CREATE TABLE document.document_templates (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  code citext NOT NULL,
  name text NOT NULL,
  document_type text NOT NULL,
  default_classification text NOT NULL
    CHECK (default_classification IN ('PUBLIC','INTERNAL','CONFIDENTIAL','RESTRICTED')),
  active boolean NOT NULL DEFAULT true,
  UNIQUE (organisation_id, code)
);

CREATE TABLE document.document_template_versions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  template_id uuid NOT NULL REFERENCES document.document_templates(id),
  version_number integer NOT NULL,
  template_object_key text NOT NULL,
  template_hash char(64) NOT NULL,
  field_schema jsonb NOT NULL,
  status text NOT NULL CHECK (status IN ('DRAFT','PUBLISHED','RETIRED')),
  created_by uuid NOT NULL REFERENCES iam.users(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (template_id, version_number)
);

CREATE TABLE document.documents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  case_id uuid NOT NULL REFERENCES case_mgmt.separation_cases(id),
  document_type text NOT NULL,
  title text NOT NULL,
  classification text NOT NULL
    CHECK (classification IN ('PUBLIC','INTERNAL','CONFIDENTIAL','RESTRICTED')),
  employee_visible boolean NOT NULL DEFAULT false,
  current_released_version_id uuid,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE document.document_versions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  document_id uuid NOT NULL REFERENCES document.documents(id),
  template_version_id uuid REFERENCES document.document_template_versions(id),
  version_number integer NOT NULL CHECK (version_number > 0),
  status text NOT NULL
    CHECK (status IN ('DRAFT','GENERATING','GENERATED','VALIDATING','UNDER_REVIEW','APPROVED',
                      'SIGNING','SIGNED','RELEASED','SUPERSEDED','REVOKED','FAILED')),
  object_key text,
  object_version_id text,
  sha256 char(64),
  mime_type text,
  size_bytes bigint CHECK (size_bytes IS NULL OR size_bytes >= 0),
  generation_input_hash char(64),
  generated_at timestamptz,
  approved_at timestamptz,
  released_at timestamptz,
  supersedes_version_id uuid REFERENCES document.document_versions(id),
  failure_code text,
  failure_detail text,
  created_by uuid NOT NULL REFERENCES iam.users(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (document_id, version_number)
);

ALTER TABLE document.documents
  ADD CONSTRAINT fk_current_released_version
  FOREIGN KEY (current_released_version_id) REFERENCES document.document_versions(id);

CREATE TABLE document.document_copy_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  document_version_id uuid NOT NULL REFERENCES document.document_versions(id),
  copy_id citext NOT NULL,
  recipient_user_id uuid NOT NULL REFERENCES iam.users(id),
  watermark_profile text NOT NULL,
  password_secret_reference text NOT NULL,
  protected_object_key text NOT NULL,
  protected_object_version_id text,
  sha256 char(64) NOT NULL,
  expires_at timestamptz NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (organisation_id, copy_id)
);

CREATE TABLE document.document_downloads (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  copy_event_id uuid NOT NULL REFERENCES document.document_copy_events(id),
  user_id uuid NOT NULL REFERENCES iam.users(id),
  request_id uuid,
  downloaded_at timestamptz NOT NULL DEFAULT now(),
  ip_hash text,
  user_agent_hash text
);

CREATE TABLE delivery.delivery_orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  case_id uuid NOT NULL REFERENCES case_mgmt.separation_cases(id),
  order_number citext NOT NULL,
  recipient_name text NOT NULL,
  recipient_phone_ciphertext bytea NOT NULL,
  recipient_address_ciphertext bytea NOT NULL,
  postal_code text NOT NULL,
  verified_at timestamptz,
  status text NOT NULL DEFAULT 'DRAFT'
    CHECK (status IN ('DRAFT','ADDRESS_VERIFICATION_PENDING','READY','IN_FULFILMENT',
                      'DELIVERED','FAILED','RETURNED','CANCELLED')),
  created_by uuid NOT NULL REFERENCES iam.users(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (organisation_id, order_number)
);

CREATE TABLE delivery.shipments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  delivery_order_id uuid NOT NULL REFERENCES delivery.delivery_orders(id),
  provider_code text NOT NULL,
  provider_account_id uuid,
  provider_shipment_id text,
  merchant_reference text NOT NULL,
  awb text,
  canonical_status text NOT NULL DEFAULT 'DRAFT',
  provider_status text,
  status_rank integer NOT NULL DEFAULT 0,
  estimated_delivery_at timestamptz,
  picked_up_at timestamptz,
  delivered_at timestamptz,
  cancelled_at timestamptz,
  row_version integer NOT NULL DEFAULT 1,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (organisation_id, provider_code, merchant_reference),
  UNIQUE (provider_code, awb)
);

CREATE TABLE delivery.shipment_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  shipment_id uuid NOT NULL REFERENCES delivery.shipments(id),
  provider_event_id text,
  canonical_status text NOT NULL,
  provider_status text,
  status_rank integer NOT NULL,
  event_time timestamptz NOT NULL,
  received_at timestamptz NOT NULL DEFAULT now(),
  location text,
  description text,
  payload_hash char(64) NOT NULL,
  sanitized_payload jsonb NOT NULL,
  UNIQUE (shipment_id, payload_hash)
);

CREATE TABLE delivery.delivery_attempts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  shipment_id uuid NOT NULL REFERENCES delivery.shipments(id),
  attempt_number integer NOT NULL CHECK (attempt_number > 0),
  attempted_at timestamptz NOT NULL,
  result text NOT NULL,
  reason_code text,
  notes text,
  UNIQUE (shipment_id, attempt_number)
);

CREATE TABLE delivery.proofs_of_delivery (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  shipment_id uuid NOT NULL UNIQUE REFERENCES delivery.shipments(id),
  proof_type text NOT NULL CHECK (proof_type IN ('OTP','SIGNATURE','PHOTO','PROVIDER_DOCUMENT')),
  object_key text,
  object_version_id text,
  sha256 char(64),
  recipient_name text,
  delivered_at timestamptz NOT NULL,
  verified_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE integration.courier_webhook_inbox (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid,
  provider_code text NOT NULL,
  provider_account_key text,
  external_event_id text,
  payload_hash char(64) NOT NULL,
  sanitized_payload jsonb NOT NULL,
  verification_level text NOT NULL
    CHECK (verification_level IN ('STRONG','CONTRACT_HEADER','PATH_SECRET_AND_ALLOWLIST','UNVERIFIED')),
  signature_valid boolean,
  processing_status text NOT NULL DEFAULT 'RECEIVED'
    CHECK (processing_status IN ('RECEIVED','PROCESSING','PROCESSED','QUARANTINED','FAILED')),
  received_at timestamptz NOT NULL DEFAULT now(),
  processed_at timestamptz,
  attempt_count integer NOT NULL DEFAULT 0,
  last_error text,
  UNIQUE (provider_code, payload_hash)
);

CREATE TABLE audit.audit_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  case_id uuid REFERENCES case_mgmt.separation_cases(id),
  actor_type text NOT NULL,
  actor_id uuid,
  actor_role_snapshot jsonb NOT NULL DEFAULT '[]'::jsonb,
  action text NOT NULL,
  resource_type text NOT NULL,
  resource_id uuid,
  previous_state jsonb,
  new_state jsonb,
  reason text,
  source text NOT NULL CHECK (source IN ('USER','AUTOMATION','API','INTEGRATION','SYSTEM')),
  correlation_id uuid,
  request_id uuid,
  occurred_at timestamptz NOT NULL,
  recorded_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE platform.idempotency_keys (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  operation text NOT NULL,
  idempotency_key text NOT NULL,
  request_hash char(64) NOT NULL,
  aggregate_type text,
  aggregate_id uuid,
  status text NOT NULL DEFAULT 'IN_PROGRESS'
    CHECK (status IN ('IN_PROGRESS','COMPLETED','FAILED_RETRYABLE','FAILED_TERMINAL')),
  response_status integer,
  response_body jsonb,
  first_seen_at timestamptz NOT NULL DEFAULT now(),
  completed_at timestamptz,
  expires_at timestamptz NOT NULL,
  UNIQUE (organisation_id, operation, idempotency_key)
);

CREATE TABLE platform.outbox_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  event_type text NOT NULL,
  schema_version integer NOT NULL DEFAULT 1,
  aggregate_type text NOT NULL,
  aggregate_id uuid NOT NULL,
  idempotency_key text NOT NULL,
  payload jsonb NOT NULL,
  status text NOT NULL DEFAULT 'PENDING'
    CHECK (status IN ('PENDING','CLAIMED','PUBLISHED','FAILED','DEAD_LETTER')),
  available_at timestamptz NOT NULL DEFAULT now(),
  claimed_by text,
  claim_expires_at timestamptz,
  attempt_count integer NOT NULL DEFAULT 0,
  last_error text,
  created_at timestamptz NOT NULL DEFAULT now(),
  published_at timestamptz,
  UNIQUE (organisation_id, event_type, idempotency_key)
);

CREATE TABLE platform.durable_jobs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid REFERENCES org.organisations(id),
  job_type text NOT NULL,
  schema_version integer NOT NULL DEFAULT 1,
  idempotency_key text NOT NULL,
  payload jsonb NOT NULL,
  priority smallint NOT NULL DEFAULT 50 CHECK (priority BETWEEN 0 AND 100),
  status text NOT NULL DEFAULT 'READY'
    CHECK (status IN ('READY','RUNNING','RETRY_WAIT','SUCCEEDED','FAILED_TERMINAL','DEAD_LETTER',
                      'CANCELLED')),
  available_at timestamptz NOT NULL DEFAULT now(),
  lease_owner text,
  lease_expires_at timestamptz,
  heartbeat_at timestamptz,
  attempt_count integer NOT NULL DEFAULT 0,
  max_attempts integer NOT NULL DEFAULT 8,
  last_error_class text,
  last_error_message text,
  created_at timestamptz NOT NULL DEFAULT now(),
  started_at timestamptz,
  completed_at timestamptz,
  UNIQUE (job_type, idempotency_key)
);

CREATE TABLE platform.dead_letter_jobs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  original_job_id uuid NOT NULL UNIQUE REFERENCES platform.durable_jobs(id),
  organisation_id uuid REFERENCES org.organisations(id),
  job_type text NOT NULL,
  payload jsonb NOT NULL,
  final_error_class text NOT NULL,
  final_error_message text NOT NULL,
  attempt_history jsonb NOT NULL,
  dead_lettered_at timestamptz NOT NULL DEFAULT now(),
  resolution_status text NOT NULL DEFAULT 'OPEN'
    CHECK (resolution_status IN ('OPEN','RETRIED','RESOLVED','CANCELLED')),
  resolved_by uuid REFERENCES iam.users(id),
  resolved_at timestamptz,
  resolution_note text
);

CREATE TABLE platform.scheduler_heartbeats (
  scheduler_name text PRIMARY KEY,
  instance_id text NOT NULL,
  is_leader boolean NOT NULL,
  process_started_at timestamptz NOT NULL,
  last_heartbeat_at timestamptz NOT NULL,
  last_tick_started_at timestamptz,
  last_tick_completed_at timestamptz,
  last_error text,
  updated_at timestamptz NOT NULL DEFAULT now()
);
