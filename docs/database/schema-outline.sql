-- Conceptual outline only. Real changes must be Alembic migrations.
CREATE TABLE separation_cases (
  id uuid PRIMARY KEY,
  organisation_id uuid NOT NULL,
  case_number varchar(64) NOT NULL,
  employee_id uuid NOT NULL,
  employment_snapshot_id uuid NOT NULL,
  separation_type varchar(40) NOT NULL,
  last_working_date date NOT NULL,
  status varchar(40) NOT NULL,
  classification varchar(20) NOT NULL,
  row_version integer NOT NULL DEFAULT 1,
  opened_at timestamptz,
  closed_at timestamptz,
  created_at timestamptz NOT NULL,
  updated_at timestamptz NOT NULL,
  UNIQUE (organisation_id, case_number)
);

CREATE TABLE courier_webhook_inbox (
  id uuid PRIMARY KEY,
  provider_code varchar(50) NOT NULL,
  external_event_id varchar(200),
  payload_hash char(64) NOT NULL,
  raw_payload jsonb NOT NULL,
  signature_valid boolean,
  processing_status varchar(30) NOT NULL,
  received_at timestamptz NOT NULL,
  processed_at timestamptz,
  attempt_count integer NOT NULL DEFAULT 0,
  last_error text,
  UNIQUE (provider_code, payload_hash)
);
