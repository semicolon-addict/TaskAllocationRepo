REVOKE ALL ON SCHEMA app_security, org, iam, employee, case_mgmt, workflow, approval,
  compliance, document, delivery, integration, audit, platform FROM PUBLIC;

GRANT USAGE ON SCHEMA app_security, org, iam, employee, case_mgmt, workflow, approval,
  compliance, document, delivery, integration, audit, platform
  TO closureos_app, closureos_worker, closureos_reporting;

GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA
  org, iam, employee, case_mgmt, workflow, approval, compliance, document, delivery
  TO closureos_app;

GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA
  integration, platform, audit
  TO closureos_worker;

GRANT INSERT ON audit.audit_events TO closureos_app;
GRANT SELECT ON audit.audit_events TO closureos_app;
REVOKE UPDATE, DELETE ON audit.audit_events FROM closureos_app, closureos_worker;

GRANT SELECT ON ALL TABLES IN SCHEMA org, employee, case_mgmt, workflow, approval,
  compliance, document, delivery, audit TO closureos_reporting;

GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA app_security
  TO closureos_app, closureos_worker, closureos_reporting;

ALTER DEFAULT PRIVILEGES IN SCHEMA org, iam, employee, case_mgmt, workflow, approval,
  compliance, document, delivery
  GRANT SELECT, INSERT, UPDATE ON TABLES TO closureos_app;

ALTER DEFAULT PRIVILEGES IN SCHEMA integration, platform, audit
  GRANT SELECT, INSERT, UPDATE ON TABLES TO closureos_worker;
