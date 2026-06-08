CREATE OR REPLACE FUNCTION app_security.current_organisation_id()
RETURNS uuid LANGUAGE sql STABLE AS $$
  SELECT NULLIF(current_setting('app.organisation_id', true), '')::uuid;
$$;

CREATE OR REPLACE FUNCTION app_security.current_user_id()
RETURNS uuid LANGUAGE sql STABLE AS $$
  SELECT NULLIF(current_setting('app.user_id', true), '')::uuid;
$$;

CREATE OR REPLACE FUNCTION app_security.current_principal_type()
RETURNS text LANGUAGE sql STABLE AS $$
  SELECT COALESCE(NULLIF(current_setting('app.principal_type', true), ''), 'anonymous');
$$;

CREATE OR REPLACE FUNCTION app_security.current_employee_id()
RETURNS uuid LANGUAGE sql STABLE AS $$
  SELECT NULLIF(current_setting('app.employee_id', true), '')::uuid;
$$;

CREATE OR REPLACE FUNCTION app_security.require_context()
RETURNS boolean LANGUAGE sql STABLE AS $$
  SELECT app_security.current_organisation_id() IS NOT NULL
     AND app_security.current_user_id() IS NOT NULL;
$$;

CREATE OR REPLACE FUNCTION app_security.has_permission(p_permission public.citext)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = iam, app_security, pg_catalog
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM iam.user_role_assignments ura
    JOIN iam.role_permissions rp ON rp.role_id = ura.role_id
    JOIN iam.permissions p ON p.id = rp.permission_id
    WHERE ura.organisation_id = app_security.current_organisation_id()
      AND ura.user_id = app_security.current_user_id()
      AND p.code = p_permission
      AND ura.revoked_at IS NULL
      AND ura.valid_from <= now()
      AND (ura.valid_until IS NULL OR ura.valid_until > now())
  )
  OR EXISTS (
    SELECT 1
    FROM iam.user_access_grants g
    WHERE g.organisation_id = app_security.current_organisation_id()
      AND g.user_id = app_security.current_user_id()
      AND g.permission_code = p_permission
      AND g.revoked_at IS NULL
      AND g.valid_from <= now()
      AND g.valid_until > now()
      AND g.resource_type = 'GLOBAL'
  )
  OR EXISTS (
    SELECT 1
    FROM iam.identity_grants g
    WHERE g.organisation_id = app_security.current_organisation_id()
      AND g.user_id = app_security.current_user_id()
      AND g.permission_code = p_permission
      AND g.revoked_at IS NULL
      AND g.valid_from <= now()
      AND g.valid_until > now()
      AND g.resource_id IS NULL
  )
  OR EXISTS (
    SELECT 1
    FROM iam.delegations d
    WHERE d.organisation_id = app_security.current_organisation_id()
      AND d.delegate_user_id = app_security.current_user_id()
      AND d.permission_code = p_permission
      AND d.accepted_at IS NOT NULL
      AND d.revoked_at IS NULL
      AND d.valid_from <= now()
      AND d.valid_until > now()
      AND d.resource_id IS NULL
  );
$$;

CREATE OR REPLACE FUNCTION app_security.can_read_case(p_case_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = case_mgmt, iam, app_security, pg_catalog
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM case_mgmt.separation_cases c
    WHERE c.id = p_case_id
      AND c.organisation_id = app_security.current_organisation_id()
      AND (
        app_security.has_permission('case.read'::public.citext)
        OR EXISTS (
          SELECT 1 FROM case_mgmt.case_participants cp
          WHERE cp.case_id = c.id
            AND cp.user_id = app_security.current_user_id()
            AND cp.valid_from <= now()
            AND (cp.valid_until IS NULL OR cp.valid_until > now())
        )
        OR (
          app_security.current_principal_type() = 'former_employee'
          AND c.employee_id = app_security.current_employee_id()
        )
        OR EXISTS (
          SELECT 1 FROM iam.identity_grants g
          WHERE g.organisation_id = c.organisation_id
            AND g.user_id = app_security.current_user_id()
            AND g.resource_type = 'CASE'
            AND g.resource_id = c.id
            AND g.permission_code = 'case.read'
            AND g.revoked_at IS NULL
            AND g.valid_from <= now()
            AND g.valid_until > now()
        )
        OR EXISTS (
          SELECT 1 FROM iam.delegations d
          WHERE d.organisation_id = c.organisation_id
            AND d.delegate_user_id = app_security.current_user_id()
            AND d.resource_type = 'CASE'
            AND d.resource_id = c.id
            AND d.permission_code = 'case.read'
            AND d.accepted_at IS NOT NULL
            AND d.revoked_at IS NULL
            AND d.valid_from <= now()
            AND d.valid_until > now()
        )
      )
  );
$$;

CREATE OR REPLACE FUNCTION app_security.can_edit_case(p_case_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = case_mgmt, iam, app_security, pg_catalog
AS $$
  SELECT EXISTS (
    SELECT 1 FROM case_mgmt.separation_cases c
    WHERE c.id = p_case_id
      AND c.organisation_id = app_security.current_organisation_id()
      AND c.status NOT IN ('ARCHIVED','CANCELLED')
      AND app_security.current_principal_type() IN ('internal','service')
      AND (
        app_security.has_permission('case.update'::public.citext)
        OR c.case_owner_user_id = app_security.current_user_id()
        OR EXISTS (
          SELECT 1 FROM iam.identity_grants g
          WHERE g.organisation_id = c.organisation_id
            AND g.user_id = app_security.current_user_id()
            AND g.resource_type = 'CASE'
            AND g.resource_id = c.id
            AND g.permission_code = 'case.update'
            AND g.revoked_at IS NULL
            AND g.valid_from <= now()
            AND g.valid_until > now()
        )
        OR EXISTS (
          SELECT 1 FROM iam.delegations d
          WHERE d.organisation_id = c.organisation_id
            AND d.delegate_user_id = app_security.current_user_id()
            AND d.resource_type = 'CASE'
            AND d.resource_id = c.id
            AND d.permission_code = 'case.update'
            AND d.accepted_at IS NOT NULL
            AND d.revoked_at IS NULL
            AND d.valid_from <= now()
            AND d.valid_until > now()
        )
      )
  );
$$;

CREATE OR REPLACE FUNCTION app_security.can_read_document(p_document_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = document, case_mgmt, app_security, pg_catalog
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM document.documents d
    WHERE d.id = p_document_id
      AND d.organisation_id = app_security.current_organisation_id()
      AND app_security.can_read_case(d.case_id)
      AND (
        app_security.current_principal_type() <> 'former_employee'
        OR d.employee_visible = true
      )
  );
$$;

-- RLS is enabled/forced here. Policies are defined in 021 and 022.
DO $$
DECLARE
  table_name text;
BEGIN
  FOREACH table_name IN ARRAY ARRAY[
    'org.organisations','org.legal_entities','org.departments','org.locations',
    'iam.users','iam.user_identities','iam.roles','iam.role_permissions',
    'iam.user_role_assignments','iam.user_access_grants','iam.identity_grants','iam.delegations',
    'employee.employees','employee.employment_records',
    'case_mgmt.employment_snapshots','case_mgmt.separation_cases',
    'case_mgmt.case_participants','case_mgmt.case_status_history',
    'workflow.workflow_definitions','workflow.workflow_versions','workflow.workflow_stages',
    'workflow.tasks','workflow.workflow_instances','workflow.task_instances',
    'workflow.task_dependencies','workflow.task_status_history',
    'approval.approval_requests','approval.approval_steps','approval.approval_decisions',
    'compliance.compliance_requirements','compliance.case_requirements',
    'compliance.evidence_records','compliance.exceptions','compliance.waivers',
    'document.document_templates','document.document_template_versions','document.documents',
    'document.document_versions','document.document_copy_events','document.document_downloads',
    'document.document_access_log',
    'delivery.delivery_orders','delivery.shipments','delivery.shipment_events',
    'delivery.delivery_attempts','delivery.proofs_of_delivery',
    'integration.courier_webhook_inbox','audit.audit_events',
    'platform.idempotency_keys','platform.outbox_events','platform.durable_jobs',
    'platform.dead_letter_jobs','platform.scheduler_heartbeats','platform.notifications_outbox'
  ]
  LOOP
    EXECUTE format('ALTER TABLE %s ENABLE ROW LEVEL SECURITY', table_name);
    EXECUTE format('ALTER TABLE %s FORCE ROW LEVEL SECURITY', table_name);
  END LOOP;
END
$$;
