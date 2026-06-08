-- Explicit write policies for commands executed under the verified end-user or service context.

-- Employee source writes normally come from scoped service adapters; authorised HR may correct current
-- employee records. Historical case snapshots remain append-only.
CREATE POLICY employees_internal_insert ON employee.employees FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.has_permission('employee.read')
  );
CREATE POLICY employees_internal_update ON employee.employees FOR UPDATE
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.has_permission('employee.read')
  )
  WITH CHECK (app_security.tenant_match(organisation_id));
CREATE POLICY employees_service_write ON employee.employees FOR ALL
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_service_account()
    AND app_security.has_permission('employee.read')
  )
  WITH CHECK (app_security.tenant_match(organisation_id));

CREATE POLICY employment_service_write ON employee.employment_records FOR ALL
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_service_account()
    AND app_security.has_permission('employee.read')
  )
  WITH CHECK (app_security.tenant_match(organisation_id));

CREATE POLICY snapshots_internal_insert ON case_mgmt.employment_snapshots FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.has_permission('case.create')
  );
CREATE POLICY snapshots_service_insert ON case_mgmt.employment_snapshots FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_service_account()
    AND app_security.has_permission('case.create')
  );

CREATE POLICY cases_internal_insert ON case_mgmt.separation_cases FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.has_permission('case.create')
  );
CREATE POLICY cases_internal_update ON case_mgmt.separation_cases FOR UPDATE
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.can_edit_case(id)
  )
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.can_edit_case(id)
  );
CREATE POLICY cases_service_write ON case_mgmt.separation_cases FOR ALL
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_service_account()
    AND app_security.can_read_case(id)
  )
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_service_account()
    AND (
      app_security.has_permission('case.create')
      OR app_security.has_permission('case.update')
    )
  );

CREATE POLICY participants_internal_write ON case_mgmt.case_participants FOR ALL
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.can_edit_case(case_id)
  )
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.can_edit_case(case_id)
  );
CREATE POLICY participants_service_write ON case_mgmt.case_participants FOR ALL
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_service_account()
    AND app_security.can_read_case(case_id)
  )
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_service_account()
  );

CREATE POLICY case_history_internal_insert ON case_mgmt.case_status_history FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.can_edit_case(case_id)
  );
CREATE POLICY case_history_former_insert ON case_mgmt.case_status_history FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_former_employee()
    AND app_security.can_read_case(case_id)
  );

-- Workflow runtime writes.
CREATE POLICY workflow_instances_internal_write ON workflow.workflow_instances FOR ALL
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.can_edit_case(case_id)
  )
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.can_edit_case(case_id)
  );

CREATE POLICY task_instances_internal_write ON workflow.task_instances FOR ALL
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.can_edit_case(case_id)
  )
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.can_edit_case(case_id)
  );
CREATE POLICY task_instances_former_update ON workflow.task_instances FOR UPDATE
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_former_employee()
    AND task_type = 'EMPLOYEE_SUBMISSION'
    AND assigned_user_id = app_security.current_user_id()
    AND app_security.can_read_case(case_id)
  )
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND task_type = 'EMPLOYEE_SUBMISSION'
    AND assigned_user_id = app_security.current_user_id()
  );
CREATE POLICY task_instances_service_write ON workflow.task_instances FOR ALL
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_service_account()
    AND app_security.can_read_case(case_id)
  )
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_service_account()
  );

CREATE POLICY task_dependencies_service_write ON workflow.task_dependencies FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY task_history_internal_insert ON workflow.task_status_history FOR INSERT
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff());
CREATE POLICY task_history_former_insert ON workflow.task_status_history FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_former_employee()
    AND EXISTS (
      SELECT 1
      FROM workflow.task_instances t
      WHERE t.id = task_status_history.task_id
        AND t.assigned_user_id = app_security.current_user_id()
    )
  );

-- Approval writes.
CREATE POLICY approval_requests_internal_write ON approval.approval_requests FOR ALL
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.can_read_case(case_id)
  )
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.can_edit_case(case_id)
  );
CREATE POLICY approval_steps_internal_update ON approval.approval_steps FOR UPDATE
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.has_permission(required_permission)
  )
  WITH CHECK (app_security.tenant_match(organisation_id));
CREATE POLICY approval_steps_service_write ON approval.approval_steps FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());
CREATE POLICY approval_decisions_internal_insert ON approval.approval_decisions FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND EXISTS (
      SELECT 1
      FROM approval.approval_requests ar
      WHERE ar.id = approval_decisions.approval_request_id
        AND app_security.can_read_case(ar.case_id)
        AND app_security.has_permission(ar.required_permission)
    )
  );

-- Employee evidence submission and operational compliance writes.
CREATE POLICY evidence_former_insert ON compliance.evidence_records FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_former_employee()
    AND app_security.can_read_case(case_id)
    AND created_by = app_security.current_user_id()
  );
CREATE POLICY waivers_internal_write ON compliance.waivers FOR ALL
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.has_permission('approval.hr')
  )
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.has_permission('approval.hr')
  );

-- Document metadata is written by internal document controllers and document services.
CREATE POLICY document_versions_internal_write ON document.document_versions FOR ALL
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.has_permission('document.manage')
  )
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.has_permission('document.manage')
  );
CREATE POLICY document_versions_service_write ON document.document_versions FOR ALL
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_service_account()
    AND app_security.has_permission('document.manage')
  )
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_service_account()
  );

CREATE POLICY document_access_internal_insert ON document.document_access_log FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND actor_user_id = app_security.current_user_id()
  );
CREATE POLICY document_access_former_insert ON document.document_access_log FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_former_employee()
    AND actor_user_id = app_security.current_user_id()
    AND app_security.can_read_case(case_id)
  );

CREATE POLICY document_downloads_internal_insert ON document.document_downloads FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND user_id = app_security.current_user_id()
  );
CREATE POLICY document_downloads_former_insert ON document.document_downloads FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_former_employee()
    AND user_id = app_security.current_user_id()
  );

-- Former employees may confirm their own address while the order is in verification.
CREATE POLICY delivery_orders_former_update ON delivery.delivery_orders FOR UPDATE
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_former_employee()
    AND status = 'ADDRESS_VERIFICATION_PENDING'
    AND app_security.can_read_case(case_id)
  )
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.can_read_case(case_id)
  );

-- Audit is insert-only for every verified principal class.
CREATE POLICY audit_internal_insert ON audit.audit_events FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND actor_id = app_security.current_user_id()
  );
CREATE POLICY audit_former_insert ON audit.audit_events FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_former_employee()
    AND actor_id = app_security.current_user_id()
  );
CREATE POLICY audit_service_insert ON audit.audit_events FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_service_account()
  );

-- Idempotency and outbox rows must be insertable in the originating user transaction.
CREATE POLICY idempotency_internal_write ON platform.idempotency_keys FOR ALL
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
  )
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
  );
CREATE POLICY idempotency_former_write ON platform.idempotency_keys FOR ALL
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_former_employee()
  )
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_former_employee()
  );

CREATE POLICY outbox_internal_insert ON platform.outbox_events FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
  );
CREATE POLICY outbox_former_insert ON platform.outbox_events FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_former_employee()
  );

CREATE POLICY notifications_internal_insert ON platform.notifications_outbox FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
  );
CREATE POLICY notifications_former_insert ON platform.notifications_outbox FOR INSERT
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_former_employee()
  );

-- Provider account and legal hold configuration.
CREATE POLICY courier_accounts_internal_write ON delivery.courier_accounts FOR ALL
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.has_permission('delivery.manage')
  )
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.has_permission('delivery.manage')
  );

CREATE POLICY legal_holds_internal_write ON compliance.legal_holds FOR ALL
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.has_permission('legal.hold.manage')
  )
  WITH CHECK (
    app_security.tenant_match(organisation_id)
    AND app_security.is_internal_staff()
    AND app_security.has_permission('legal.hold.manage')
  );
