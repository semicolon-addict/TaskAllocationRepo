CREATE TABLE delivery.courier_providers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code citext NOT NULL UNIQUE,
  name text NOT NULL,
  adapter_version text NOT NULL,
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE delivery.courier_accounts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  provider_id uuid NOT NULL REFERENCES delivery.courier_providers(id),
  account_name text NOT NULL,
  environment text NOT NULL CHECK (environment IN ('SANDBOX','PRODUCTION')),
  credential_secret_reference text NOT NULL,
  webhook_secret_reference text NOT NULL,
  pickup_location_code text,
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (organisation_id, provider_id, account_name, environment)
);

ALTER TABLE delivery.shipments
  ADD CONSTRAINT fk_shipments_provider_account
  FOREIGN KEY (provider_account_id) REFERENCES delivery.courier_accounts(id);

ALTER TABLE integration.courier_webhook_inbox
  ALTER COLUMN organisation_id SET NOT NULL,
  ADD CONSTRAINT fk_webhook_inbox_org
    FOREIGN KEY (organisation_id) REFERENCES org.organisations(id);

CREATE TABLE integration.signature_envelopes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  case_id uuid NOT NULL REFERENCES case_mgmt.separation_cases(id),
  document_version_id uuid NOT NULL REFERENCES document.document_versions(id),
  provider_code text NOT NULL,
  merchant_reference text NOT NULL,
  provider_envelope_id text,
  status text NOT NULL
    CHECK (status IN ('DRAFT','CREATED','SENT','VIEWED','PARTIALLY_SIGNED','SIGNED',
                      'DECLINED','EXPIRED','CANCELLED','FAILED','UNKNOWN')),
  unsigned_sha256 char(64) NOT NULL,
  signed_sha256 char(64),
  completion_certificate_sha256 char(64),
  created_at timestamptz NOT NULL DEFAULT now(),
  completed_at timestamptz,
  row_version integer NOT NULL DEFAULT 1,
  UNIQUE (organisation_id, provider_code, merchant_reference),
  UNIQUE (provider_code, provider_envelope_id)
);

CREATE TABLE integration.settlement_imports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  case_id uuid NOT NULL REFERENCES case_mgmt.separation_cases(id),
  source_system text NOT NULL,
  source_batch_id text NOT NULL,
  source_version integer NOT NULL CHECK (source_version > 0),
  source_employee_reference text NOT NULL,
  calculation_date date NOT NULL,
  currency char(3) NOT NULL,
  gross_payable numeric(18,2) NOT NULL,
  recoveries numeric(18,2) NOT NULL DEFAULT 0,
  reimbursements numeric(18,2) NOT NULL DEFAULT 0,
  withholding numeric(18,2) NOT NULL DEFAULT 0,
  net_payable numeric(18,2) NOT NULL,
  payment_status text NOT NULL
    CHECK (payment_status IN ('CALCULATED','APPROVED','PAYMENT_PENDING','PAID','FAILED','REVERSED')),
  payment_reference text,
  payload_hash char(64) NOT NULL,
  payload_signature_valid boolean NOT NULL,
  supersedes_import_id uuid REFERENCES integration.settlement_imports(id),
  employee_visible boolean NOT NULL DEFAULT false,
  imported_at timestamptz NOT NULL DEFAULT now(),
  approved_by uuid REFERENCES iam.users(id),
  approved_at timestamptz,
  UNIQUE (organisation_id, source_system, source_batch_id, source_version, source_employee_reference)
);

CREATE TABLE integration.settlement_line_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  settlement_import_id uuid NOT NULL REFERENCES integration.settlement_imports(id),
  line_code text NOT NULL,
  line_type text NOT NULL CHECK (line_type IN ('EARNING','RECOVERY','REIMBURSEMENT','WITHHOLDING')),
  description text NOT NULL,
  amount numeric(18,2) NOT NULL,
  employee_visible boolean NOT NULL DEFAULT false,
  sequence_number integer NOT NULL CHECK (sequence_number > 0),
  UNIQUE (settlement_import_id, line_code)
);

CREATE TABLE compliance.legal_holds (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organisation_id uuid NOT NULL REFERENCES org.organisations(id),
  hold_number citext NOT NULL,
  scope_type text NOT NULL CHECK (scope_type IN ('CASE','EMPLOYEE','DOCUMENT','LEGAL_ENTITY','QUERY')),
  scope_id uuid,
  scope_query jsonb,
  reason text NOT NULL,
  legal_owner_user_id uuid NOT NULL REFERENCES iam.users(id),
  status text NOT NULL DEFAULT 'ACTIVE'
    CHECK (status IN ('ACTIVE','RELEASE_PENDING','RELEASED')),
  started_at timestamptz NOT NULL DEFAULT now(),
  review_at timestamptz NOT NULL,
  released_at timestamptz,
  released_by uuid REFERENCES iam.users(id),
  release_reason text,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (organisation_id, hold_number),
  CHECK (
    (scope_type = 'QUERY' AND scope_query IS NOT NULL)
    OR (scope_type <> 'QUERY' AND scope_id IS NOT NULL)
  )
);

CREATE INDEX ix_courier_accounts_active
  ON delivery.courier_accounts (organisation_id, provider_id)
  WHERE active;

CREATE INDEX ix_signature_envelopes_open
  ON integration.signature_envelopes (organisation_id, status, created_at)
  WHERE status NOT IN ('SIGNED','DECLINED','EXPIRED','CANCELLED','FAILED');

CREATE INDEX ix_settlement_case_version
  ON integration.settlement_imports (organisation_id, case_id, source_version DESC);

CREATE INDEX ix_legal_holds_active
  ON compliance.legal_holds (organisation_id, review_at)
  WHERE status = 'ACTIVE';
