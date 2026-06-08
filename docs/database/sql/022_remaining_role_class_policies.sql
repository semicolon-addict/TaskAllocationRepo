-- Remaining table policies not covered in 021.

-- Organisation related.
CREATE POLICY legal_entities_internal ON org.legal_entities FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff());
CREATE POLICY legal_entities_former ON org.legal_entities FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee());
CREATE POLICY legal_entities_service ON org.legal_entities FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

-- IAM.
CREATE POLICY users_internal ON iam.users FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND (id = app_security.current_user_id() OR app_security.has_permission('user.read')));
CREATE POLICY users_former_self ON iam.users FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND id = app_security.current_user_id());
CREATE POLICY users_service ON iam.users FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account()
         AND app_security.has_permission('user.read'));

CREATE POLICY identities_internal ON iam.user_identities FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND (user_id = app_security.current_user_id()
              OR app_security.has_permission('access.manage')));
CREATE POLICY identities_former_self ON iam.user_identities FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND user_id = app_security.current_user_id());
CREATE POLICY identities_service_self ON iam.user_identities FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account()
         AND user_id = app_security.current_user_id());

CREATE POLICY roles_internal ON iam.roles FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff());
CREATE POLICY roles_service ON iam.roles FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY role_permissions_internal ON iam.role_permissions FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff());
CREATE POLICY role_permissions_service ON iam.role_permissions FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY user_roles_internal_manage ON iam.user_role_assignments FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.has_permission('access.manage'))
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
              AND app_security.has_permission('access.manage'));
CREATE POLICY user_roles_subject ON iam.user_role_assignments FOR SELECT
  USING (app_security.tenant_match(organisation_id)
         AND user_id = app_security.current_user_id());
CREATE POLICY user_roles_service ON iam.user_role_assignments FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY user_grants_internal_manage ON iam.user_access_grants FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.has_permission('access.manage'))
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
              AND app_security.has_permission('access.manage'));
CREATE POLICY user_grants_subject ON iam.user_access_grants FOR SELECT
  USING (app_security.tenant_match(organisation_id)
         AND user_id = app_security.current_user_id());
CREATE POLICY user_grants_service ON iam.user_access_grants FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

-- Employment records.
CREATE POLICY employment_internal ON employee.employment_records FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.has_permission('employee.read'));
CREATE POLICY employment_former ON employee.employment_records FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND employee_id = app_security.current_employee_id());
CREATE POLICY employment_service ON employee.employment_records FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account()
         AND app_security.has_permission('employee.read'));

-- Case participants and history.
CREATE POLICY participants_internal ON case_mgmt.case_participants FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.can_read_case(case_id));
CREATE POLICY participants_former_self ON case_mgmt.case_participants FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND user_id = app_security.current_user_id());
CREATE POLICY participants_service ON case_mgmt.case_participants FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account()
         AND app_security.can_read_case(case_id));

CREATE POLICY case_history_internal ON case_mgmt.case_status_history FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.can_read_case(case_id));
CREATE POLICY case_history_former ON case_mgmt.case_status_history FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND app_security.can_read_case(case_id));
CREATE POLICY case_history_service ON case_mgmt.case_status_history FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account()
         AND app_security.can_read_case(case_id))
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

-- Workflow runtime internals.
CREATE POLICY workflow_instances_internal ON workflow.workflow_instances FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.can_read_case(case_id));
CREATE POLICY workflow_instances_former ON workflow.workflow_instances FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND app_security.can_read_case(case_id));
CREATE POLICY workflow_instances_service ON workflow.workflow_instances FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY task_dependencies_internal ON workflow.task_dependencies FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff());
CREATE POLICY task_dependencies_service ON workflow.task_dependencies FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY task_history_internal ON workflow.task_status_history FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff());
CREATE POLICY task_history_former ON workflow.task_status_history FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND EXISTS (
           SELECT 1
           FROM workflow.task_instances t
           JOIN case_mgmt.separation_cases c ON c.id = t.case_id
           WHERE t.id = task_status_history.task_id
             AND c.employee_id = app_security.current_employee_id()
         ));
CREATE POLICY task_history_service ON workflow.task_status_history FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

-- Approval decisions: former employee sees decisions only through authorised case.
CREATE POLICY approval_decisions_internal ON approval.approval_decisions FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff());
CREATE POLICY approval_decisions_former ON approval.approval_decisions FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND EXISTS (
           SELECT 1
           FROM approval.approval_requests ar
           JOIN case_mgmt.separation_cases c ON c.id = ar.case_id
           WHERE ar.id = approval_decisions.approval_request_id
             AND c.employee_id = app_security.current_employee_id()
         ));
CREATE POLICY approval_decisions_service ON approval.approval_decisions FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY waivers_internal ON compliance.waivers FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.can_read_case(case_id));
CREATE POLICY waivers_service ON compliance.waivers FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

-- Document configuration.
CREATE POLICY document_templates_internal ON document.document_templates FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.has_permission('document.manage'))
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
              AND app_security.has_permission('document.manage'));
CREATE POLICY document_templates_service ON document.document_templates FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY document_template_versions_internal ON document.document_template_versions FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.has_permission('document.manage'))
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
              AND app_security.has_permission('document.manage'));
CREATE POLICY document_template_versions_service ON document.document_template_versions FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY document_copies_internal ON document.document_copy_events FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.has_permission('document.audit'));
CREATE POLICY document_copies_former ON document.document_copy_events FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND recipient_user_id = app_security.current_user_id());
CREATE POLICY document_copies_service ON document.document_copy_events FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY document_downloads_internal ON document.document_downloads FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.has_permission('document.audit'));
CREATE POLICY document_downloads_former ON document.document_downloads FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND user_id = app_security.current_user_id());
CREATE POLICY document_downloads_service ON document.document_downloads FOR INSERT
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

-- Shipment, attempts and proof.
CREATE POLICY shipments_internal ON delivery.shipments FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND EXISTS (
           SELECT 1 FROM delivery.delivery_orders o
           WHERE o.id = shipments.delivery_order_id
             AND app_security.can_read_case(o.case_id)
         ));
CREATE POLICY shipments_former ON delivery.shipments FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND EXISTS (
           SELECT 1 FROM delivery.delivery_orders o
           WHERE o.id = shipments.delivery_order_id
             AND app_security.can_read_case(o.case_id)
         ));
CREATE POLICY shipments_service ON delivery.shipments FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY delivery_attempts_internal ON delivery.delivery_attempts FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff());
CREATE POLICY delivery_attempts_former ON delivery.delivery_attempts FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND EXISTS (
           SELECT 1
           FROM delivery.shipments s
           JOIN delivery.delivery_orders o ON o.id = s.delivery_order_id
           WHERE s.id = delivery_attempts.shipment_id
             AND app_security.can_read_case(o.case_id)
         ));
CREATE POLICY delivery_attempts_service ON delivery.delivery_attempts FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY pod_internal ON delivery.proofs_of_delivery FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff());
CREATE POLICY pod_former ON delivery.proofs_of_delivery FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND EXISTS (
           SELECT 1
           FROM delivery.shipments s
           JOIN delivery.delivery_orders o ON o.id = s.delivery_order_id
           WHERE s.id = proofs_of_delivery.shipment_id
             AND app_security.can_read_case(o.case_id)
         ));
CREATE POLICY pod_service ON delivery.proofs_of_delivery FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

-- Integration and durable platform tables are service-only, with scoped internal observability reads.
CREATE POLICY webhook_service ON integration.courier_webhook_inbox FOR ALL
  USING ((organisation_id IS NULL OR app_security.tenant_match(organisation_id))
         AND app_security.is_service_account())
  WITH CHECK ((organisation_id IS NULL OR app_security.tenant_match(organisation_id))
              AND app_security.is_service_account());
CREATE POLICY webhook_internal_read ON integration.courier_webhook_inbox FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.has_permission('delivery.manage'));

CREATE POLICY idempotency_service ON platform.idempotency_keys FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY outbox_service ON platform.outbox_events FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY jobs_service ON platform.durable_jobs FOR ALL
  USING ((organisation_id IS NULL OR app_security.tenant_match(organisation_id))
         AND app_security.is_service_account())
  WITH CHECK ((organisation_id IS NULL OR app_security.tenant_match(organisation_id))
              AND app_security.is_service_account());

CREATE POLICY dead_letter_service ON platform.dead_letter_jobs FOR ALL
  USING ((organisation_id IS NULL OR app_security.tenant_match(organisation_id))
         AND app_security.is_service_account())
  WITH CHECK ((organisation_id IS NULL OR app_security.tenant_match(organisation_id))
              AND app_security.is_service_account());

-- Scheduler heartbeat is platform-global by scheduler name; only service principals may access it.
CREATE POLICY scheduler_service ON platform.scheduler_heartbeats FOR ALL
  USING (app_security.is_service_account())
  WITH CHECK (app_security.is_service_account());
