-- Principal classes share database runtime roles, so explicit deny guards use RESTRICTIVE policies.
-- This makes the former-employee denial durable even if a future permissive policy is added.

CREATE POLICY workflow_definitions_deny_former
  ON workflow.workflow_definitions AS RESTRICTIVE FOR SELECT
  USING (NOT app_security.is_former_employee());

CREATE POLICY workflow_versions_deny_former
  ON workflow.workflow_versions AS RESTRICTIVE FOR SELECT
  USING (NOT app_security.is_former_employee());

CREATE POLICY workflow_stages_deny_former
  ON workflow.workflow_stages AS RESTRICTIVE FOR SELECT
  USING (NOT app_security.is_former_employee());

CREATE POLICY workflow_tasks_deny_former
  ON workflow.tasks AS RESTRICTIVE FOR SELECT
  USING (NOT app_security.is_former_employee());

CREATE POLICY compliance_requirements_deny_former
  ON compliance.compliance_requirements AS RESTRICTIVE FOR SELECT
  USING (NOT app_security.is_former_employee());

CREATE POLICY document_templates_deny_former
  ON document.document_templates AS RESTRICTIVE FOR SELECT
  USING (NOT app_security.is_former_employee());

CREATE POLICY document_template_versions_deny_former
  ON document.document_template_versions AS RESTRICTIVE FOR SELECT
  USING (NOT app_security.is_former_employee());

CREATE POLICY notifications_outbox_deny_former
  ON platform.notifications_outbox AS RESTRICTIVE FOR SELECT
  USING (NOT app_security.is_former_employee());

CREATE POLICY delegations_deny_former
  ON iam.delegations AS RESTRICTIVE FOR SELECT
  USING (NOT app_security.is_former_employee());

CREATE POLICY courier_accounts_deny_former
  ON delivery.courier_accounts AS RESTRICTIVE FOR SELECT
  USING (NOT app_security.is_former_employee());

CREATE POLICY legal_holds_deny_former
  ON compliance.legal_holds AS RESTRICTIVE FOR SELECT
  USING (NOT app_security.is_former_employee());

CREATE POLICY webhook_inbox_deny_former
  ON integration.courier_webhook_inbox AS RESTRICTIVE FOR SELECT
  USING (NOT app_security.is_former_employee());

CREATE POLICY identity_grants_former_self
  ON iam.identity_grants FOR SELECT
  USING (
    app_security.tenant_match(organisation_id)
    AND app_security.is_former_employee()
    AND user_id = app_security.current_user_id()
  );
