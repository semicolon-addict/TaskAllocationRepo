-- ClosureOS PostgreSQL foundation.
-- Run as migration owner, never as the application runtime role.

CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS citext;

CREATE SCHEMA IF NOT EXISTS app_security;
CREATE SCHEMA IF NOT EXISTS org;
CREATE SCHEMA IF NOT EXISTS iam;
CREATE SCHEMA IF NOT EXISTS employee;
CREATE SCHEMA IF NOT EXISTS case_mgmt;
CREATE SCHEMA IF NOT EXISTS workflow;
CREATE SCHEMA IF NOT EXISTS approval;
CREATE SCHEMA IF NOT EXISTS compliance;
CREATE SCHEMA IF NOT EXISTS document;
CREATE SCHEMA IF NOT EXISTS delivery;
CREATE SCHEMA IF NOT EXISTS integration;
CREATE SCHEMA IF NOT EXISTS audit;
CREATE SCHEMA IF NOT EXISTS platform;

CREATE OR REPLACE FUNCTION app_security.current_organisation_id()
RETURNS uuid
LANGUAGE sql
STABLE
AS $$
  SELECT NULLIF(current_setting('app.organisation_id', true), '')::uuid;
$$;

CREATE OR REPLACE FUNCTION app_security.current_user_id()
RETURNS uuid
LANGUAGE sql
STABLE
AS $$
  SELECT NULLIF(current_setting('app.user_id', true), '')::uuid;
$$;

CREATE OR REPLACE FUNCTION app_security.current_principal_type()
RETURNS text
LANGUAGE sql
STABLE
AS $$
  SELECT COALESCE(NULLIF(current_setting('app.principal_type', true), ''), 'anonymous');
$$;

CREATE OR REPLACE FUNCTION app_security.current_employee_id()
RETURNS uuid
LANGUAGE sql
STABLE
AS $$
  SELECT NULLIF(current_setting('app.employee_id', true), '')::uuid;
$$;

CREATE OR REPLACE FUNCTION app_security.require_context()
RETURNS boolean
LANGUAGE sql
STABLE
AS $$
  SELECT app_security.current_organisation_id() IS NOT NULL
     AND app_security.current_user_id() IS NOT NULL;
$$;
