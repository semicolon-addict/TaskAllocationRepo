ALTER TABLE delivery.courier_accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE delivery.courier_accounts FORCE ROW LEVEL SECURITY;
ALTER TABLE integration.signature_envelopes ENABLE ROW LEVEL SECURITY;
ALTER TABLE integration.signature_envelopes FORCE ROW LEVEL SECURITY;
ALTER TABLE integration.settlement_imports ENABLE ROW LEVEL SECURITY;
ALTER TABLE integration.settlement_imports FORCE ROW LEVEL SECURITY;
ALTER TABLE integration.settlement_line_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE integration.settlement_line_items FORCE ROW LEVEL SECURITY;
ALTER TABLE compliance.legal_holds ENABLE ROW LEVEL SECURITY;
ALTER TABLE compliance.legal_holds FORCE ROW LEVEL SECURITY;

CREATE POLICY courier_accounts_internal ON delivery.courier_accounts FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.has_permission('delivery.manage'));
CREATE POLICY courier_accounts_service ON delivery.courier_accounts FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY signature_internal ON integration.signature_envelopes FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.can_read_case(case_id));
CREATE POLICY signature_service ON integration.signature_envelopes FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY settlement_internal ON integration.settlement_imports FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.can_read_case(case_id));
CREATE POLICY settlement_former ON integration.settlement_imports FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND employee_visible
         AND app_security.can_read_case(case_id));
CREATE POLICY settlement_service ON integration.settlement_imports FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY settlement_lines_internal ON integration.settlement_line_items FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND EXISTS (
           SELECT 1 FROM integration.settlement_imports s
           WHERE s.id = settlement_line_items.settlement_import_id
             AND app_security.can_read_case(s.case_id)
         ));
CREATE POLICY settlement_lines_former ON integration.settlement_line_items FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_former_employee()
         AND employee_visible
         AND EXISTS (
           SELECT 1 FROM integration.settlement_imports s
           WHERE s.id = settlement_line_items.settlement_import_id
             AND s.employee_visible
             AND app_security.can_read_case(s.case_id)
         ));
CREATE POLICY settlement_lines_service ON integration.settlement_line_items FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());

CREATE POLICY legal_holds_internal ON compliance.legal_holds FOR SELECT
  USING (app_security.tenant_match(organisation_id) AND app_security.is_internal_staff()
         AND app_security.has_permission('audit.read'));
CREATE POLICY legal_holds_service ON compliance.legal_holds FOR ALL
  USING (app_security.tenant_match(organisation_id) AND app_security.is_service_account())
  WITH CHECK (app_security.tenant_match(organisation_id) AND app_security.is_service_account());
