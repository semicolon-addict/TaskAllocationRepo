-- Explicit role-class predicates and policies.
-- Policies are permissive within a command; the helper conditions intentionally remain restrictive.

CREATE OR REPLACE FUNCTION app_security.is_internal_staff()
RETURNS boolean LANGUAGE sql STABLE AS $$
  SELECT app_security.current_principal_type() = 'internal';
$$;

CREATE OR REPLACE FUNCTION app_security.is_former_employee()
RETURNS boolean LANGUAGE sql STABLE AS $$
  SELECT app_security.current_principal_type() = 'former_employee';
$$;

CREATE OR REPLACE FUNCTION app_security.is_service_account()
RETURNS boolean LANGUAGE sql STABLE AS $$
  SELECT app_security.current_principal_type() = 'service';
$$;

CREATE OR REPLACE FUNCTION app_security.tenant_match(p_organisation_id uuid)
RETURNS boolean LANGUAGE sql STABLE AS $$
  SELECT p_organisation_id = app_security.current_organisation_id()
     AND app_security.require_context();
$$;

-- Enable/force RLS on every exact tenant-owned table added in 011.
ALTER TABLE org.organisations ENABLE ROW LEVEL SECURITY;
ALTER TABLE org.organisations FORCE ROW LEVEL SECURITY;
ALTER TABLE org.departments ENABLE ROW LEVEL SECURITY;
ALTER TABLE org.departments FORCE ROW LEVEL SECURITY;
ALTER TABLE org.locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE org.locations FORCE ROW LEVEL SECURITY;
ALTER TABLE workflow.workflow_definitions ENABLE ROW LEVEL SECURITY;
ALTER TABLE workflow.workflow_definitions FORCE ROW LEVEL SECURITY;
ALTER TABLE workflow.workflow_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE workflow.workflow_versions FORCE ROW LEVEL SECURITY;
ALTER TABLE workflow.workflow_stages ENABLE ROW LEVEL SECURITY;
ALTER TABLE workflow.workflow_stages FORCE ROW LEVEL SECURITY;
ALTER TABLE workflow.tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE workflow.tasks FORCE ROW LEVEL SECURITY;
ALTER TABLE approval.approval_steps ENABLE ROW LEVEL SECURITY;
ALTER TABLE approval.approval_steps FORCE ROW LEVEL SECURITY;
ALTER TABLE compliance.compliance_requirements ENABLE ROW LEVEL SECURITY;
ALTER TABLE compliance.compliance_requirements FORCE ROW LEVEL SECURITY;
ALTER TABLE compliance.case_requirements ENABLE ROW LEVEL SECURITY;
ALTER TABLE compliance.case_requirements FORCE ROW LEVEL SECURITY;
ALTER TABLE compliance.evidence_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE compliance.evidence_records FORCE ROW LEVEL SECURITY;
ALTER TABLE document.document_access_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE document.document_access_log FORCE ROW LEVEL SECURITY;
ALTER TABLE platform.notifications_outbox ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.notifications_outbox FORCE ROW LEVEL SECURITY;
ALTER TABLE iam.identity_grants ENABLE ROW LEVEL SECURITY;
ALTER TABLE iam.identity_grants FORCE ROW LEVEL SECURITY;
ALTER TABLE iam.delegations ENABLE ROW LEVEL SECURITY;
ALTER TABLE iam.delegations FORCE ROW LEVEL SECURITY;

-- Organisation: all authenticated classes can read only their tenant. Only internal access managers
-- and explicitly scoped services can update.
CREATE POLICY organisations_internal_select ON org.organisations FOR SELECT
  USING (app_security.tenant_match(id) AND app_security.is_internal_staff());
CREATE POLICY organisations_former_select ON org.organisations FOR SELECT
  USING (app_security.tenant_match(id) AND app_security.is_former_employee());
CREATE POLICY organisations_service_select ON org.organisations FOR SELECT
  USING (app_security.tenant_match(id) AND app_security.is_service_account());
CREATE POLICY organisations_internal_update ON org.organisations FOR UPDATE
  USING (app_security.tenant_match(id) AND app_security.is_internal_staff()
         AND app_security.has_permission('access.manage'))
  WITH CHECK (app_security.tenant_match(id));

-- Departments and locations are directory metadata. Former employees may read their tenant directory
-- but cannot mutate it.
CREATE POLICY departments_internal_all ON org.departments FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff());
CREATE POLICY departments_former_select ON org.departments FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee());
CREATE POLICY departments_service_select ON org.departments FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY locations_internal_all ON org.locations FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff());
CREATE POLICY locations_former_select ON org.locations FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee());
CREATE POLICY locations_service_select ON org.locations FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

-- Employees and snapshots.
CREATE POLICY employees_internal_select_v2 ON employee.employees FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.has_permission('employee.read'));
CREATE POLICY employees_former_self_v2 ON employee.employees FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND id = app_security.current_employee_id());
CREATE POLICY employees_service_select_v2 ON employee.employees FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account()
         AND app_security.has_permission('employee.read'));

CREATE POLICY snapshots_internal_select_v2 ON case_mgmt.employment_snapshots FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND EXISTS (
           SELECT 1 FROM case_mgmt.separation_cases c
           WHERE c.employment_snapshot_id = employment_snapshots.id
             AND app_security.can_read_case(c.id)
         ));
CREATE POLICY snapshots_former_select_v2 ON case_mgmt.employment_snapshots FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND employee_id = app_security.current_employee_id()
         AND EXISTS (
           SELECT 1 FROM case_mgmt.separation_cases c
           WHERE c.employment_snapshot_id = employment_snapshots.id
             AND c.employee_id = app_security.current_employee_id()
         ));
CREATE POLICY snapshots_service_select_v2 ON case_mgmt.employment_snapshots FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account()
         AND app_security.has_permission('case.read'));

-- Separation cases.
CREATE POLICY cases_internal_select_v2 ON case_mgmt.separation_cases FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.can_read_case(id));
CREATE POLICY cases_former_select_v2 ON case_mgmt.separation_cases FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND employee_id = app_security.current_employee_id());
CREATE POLICY cases_service_select_v2 ON case_mgmt.separation_cases FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account()
         AND app_security.has_permission('case.read'));

-- Workflow definitions and stage/task templates are internal/service configuration only.
CREATE POLICY workflow_def_internal ON workflow.workflow_definitions FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff());
CREATE POLICY workflow_def_service ON workflow.workflow_definitions FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY workflow_ver_internal ON workflow.workflow_versions FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff());
CREATE POLICY workflow_ver_service ON workflow.workflow_versions FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY workflow_stage_internal ON workflow.workflow_stages FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff());
CREATE POLICY workflow_stage_service ON workflow.workflow_stages FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY workflow_tasks_internal ON workflow.tasks FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff());
CREATE POLICY workflow_tasks_service ON workflow.tasks FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

-- Task instances are case-scoped for internal and former employees, and service accounts need scope.
CREATE POLICY task_instances_internal_v2 ON workflow.task_instances FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.can_read_case(case_id));
CREATE POLICY task_instances_former_v2 ON workflow.task_instances FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND EXISTS (
           SELECT 1 FROM case_mgmt.separation_cases c
           WHERE c.id = task_instances.case_id
             AND c.employee_id = app_security.current_employee_id()
         )
         AND task_type IN ('EMPLOYEE_SUBMISSION','APPROVAL','DOCUMENT_GENERATION',
                           'COURIER_DISPATCH','CLOSURE_GATE'));
CREATE POLICY task_instances_service_v2 ON workflow.task_instances FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account()
         AND app_security.has_permission('case.read'));

-- Approval request and step policies.
CREATE POLICY approval_requests_internal_v2 ON approval.approval_requests FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.can_read_case(case_id));
CREATE POLICY approval_requests_former_v2 ON approval.approval_requests FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND EXISTS (
           SELECT 1 FROM case_mgmt.separation_cases c
           WHERE c.id = approval_requests.case_id
             AND c.employee_id = app_security.current_employee_id()
         ));
CREATE POLICY approval_requests_service_v2 ON approval.approval_requests FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account()
         AND app_security.has_permission('case.read'));

CREATE POLICY approval_steps_internal ON approval.approval_steps FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND EXISTS (
           SELECT 1 FROM approval.approval_requests ar
           WHERE ar.id = approval_steps.approval_request_id
             AND app_security.can_read_case(ar.case_id)
         ));
CREATE POLICY approval_steps_former ON approval.approval_steps FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND EXISTS (
           SELECT 1
           FROM approval.approval_requests ar
           JOIN case_mgmt.separation_cases c ON c.id = ar.case_id
           WHERE ar.id = approval_steps.approval_request_id
             AND c.employee_id = app_security.current_employee_id()
         ));
CREATE POLICY approval_steps_service ON approval.approval_steps FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account()
         AND app_security.has_permission('case.read'));

-- Compliance requirements are internal/service config. Case requirements and evidence are case-scoped.
CREATE POLICY compliance_req_internal ON compliance.compliance_requirements FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff());
CREATE POLICY compliance_req_service ON compliance.compliance_requirements FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY case_req_internal ON compliance.case_requirements FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.can_read_case(case_id))
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
              AND app_security.can_edit_case(case_id));
CREATE POLICY case_req_former ON compliance.case_requirements FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND EXISTS (
           SELECT 1 FROM case_mgmt.separation_cases c
           WHERE c.id = case_requirements.case_id
             AND c.employee_id = app_security.current_employee_id()
         ));
CREATE POLICY case_req_service ON compliance.case_requirements FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY evidence_internal ON compliance.evidence_records FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.can_read_case(case_id))
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
              AND app_security.can_edit_case(case_id));
CREATE POLICY evidence_former ON compliance.evidence_records FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND employee_visible
         AND EXISTS (
           SELECT 1 FROM case_mgmt.separation_cases c
           WHERE c.id = evidence_records.case_id
             AND c.employee_id = app_security.current_employee_id()
         ));
CREATE POLICY evidence_service ON compliance.evidence_records FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account()
         AND app_security.has_permission('case.read'));

CREATE POLICY exceptions_internal_v2 ON compliance.exceptions FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.can_read_case(case_id))
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
              AND app_security.can_edit_case(case_id));
CREATE POLICY exceptions_former_v2 ON compliance.exceptions FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND employee_visible
         AND EXISTS (
           SELECT 1 FROM case_mgmt.separation_cases c
           WHERE c.id = exceptions.case_id
             AND c.employee_id = app_security.current_employee_id()
         ));
CREATE POLICY exceptions_service_v2 ON compliance.exceptions FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account()
         AND app_security.has_permission('case.read'));

-- Documents and access log.
CREATE POLICY documents_internal_v2 ON document.documents FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.can_read_case(case_id));
CREATE POLICY documents_former_v2 ON document.documents FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND employee_visible AND app_security.can_read_case(case_id));
CREATE POLICY documents_service_v2 ON document.documents FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account()
         AND app_security.has_permission('document.manage'));

CREATE POLICY document_versions_internal_v2 ON document.document_versions FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND EXISTS (
           SELECT 1 FROM document.documents d
           WHERE d.id = document_versions.document_id
             AND app_security.can_read_case(d.case_id)
         ));
CREATE POLICY document_versions_former_v2 ON document.document_versions FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND status = 'RELEASED'
         AND EXISTS (
           SELECT 1 FROM document.documents d
           WHERE d.id = document_versions.document_id
             AND d.employee_visible
             AND app_security.can_read_case(d.case_id)
         ));
CREATE POLICY document_versions_service_v2 ON document.document_versions FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account()
         AND app_security.has_permission('document.manage'));

CREATE POLICY doc_access_internal ON document.document_access_log FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.has_permission('document.audit'));
CREATE POLICY doc_access_former ON document.document_access_log FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND actor_user_id = app_security.current_user_id());
CREATE POLICY doc_access_service_insert ON document.document_access_log FOR INSERT
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

-- Delivery.
CREATE POLICY delivery_orders_internal_v2 ON delivery.delivery_orders FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.can_read_case(case_id))
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
              AND app_security.can_edit_case(case_id));
CREATE POLICY delivery_orders_former_v2 ON delivery.delivery_orders FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND app_security.can_read_case(case_id));
CREATE POLICY delivery_orders_service_v2 ON delivery.delivery_orders FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY shipment_events_internal ON delivery.shipment_events FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff());
CREATE POLICY shipment_events_former ON delivery.shipment_events FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND EXISTS (
           SELECT 1
           FROM delivery.shipments s
           JOIN delivery.delivery_orders o ON o.id = s.delivery_order_id
           WHERE s.id = shipment_events.shipment_id
             AND app_security.can_read_case(o.case_id)
         ));
CREATE POLICY shipment_events_service ON delivery.shipment_events FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

-- Notification outbox is internal/service only. Former employees see delivery results through
-- application projections, never the raw recipient/template queue.
CREATE POLICY notifications_internal ON platform.notifications_outbox FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.has_permission('case.read'));
CREATE POLICY notifications_service ON platform.notifications_outbox FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

-- Audit.
CREATE POLICY audit_internal_v2 ON audit.audit_events FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND (app_security.has_permission('audit.read')
              OR (case_id IS NOT NULL AND app_security.can_read_case(case_id))));
CREATE POLICY audit_former_v2 ON audit.audit_events FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND case_id IS NOT NULL
         AND app_security.can_read_case(case_id)
         AND action IN ('TASK_ASSIGNED','TASK_SUBMITTED','STATUS_CHANGED','DOCUMENT_RELEASED',
                        'DOCUMENT_DOWNLOADED','SHIPMENT_STATUS_CHANGED','CASE_CLOSED'));
CREATE POLICY audit_service_insert_v2 ON audit.audit_events FOR INSERT
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

-- Identity grants and delegations.
CREATE POLICY identity_grants_internal ON iam.identity_grants FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.has_permission('access.manage'))
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
              AND app_security.has_permission('access.manage'));
CREATE POLICY identity_grants_subject ON iam.identity_grants FOR SELECT
  USING (app_security.tenant_match(organisation_id)
         AND user_id = app_security.current_user_id());
CREATE POLICY identity_grants_service ON iam.identity_grants FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY delegations_internal ON iam.delegations FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND (delegator_user_id = app_security.current_user_id()
              OR delegate_user_id = app_security.current_user_id()
              OR app_security.has_permission('access.manage')))
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff());
CREATE POLICY delegations_service ON iam.delegations FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account());
