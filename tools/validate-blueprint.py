from __future__ import annotations

import json
import re
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[1]
failures: list[str] = []
IGNORED_PARTS = {
    ".git",
    ".mypy_cache",
    ".next",
    ".pytest_cache",
    ".ruff_cache",
    ".turbo",
    "build",
    "coverage",
    "dist",
    "node_modules",
    "out",
    "playwright-report",
    "__pycache__",
}


def is_repository_source(path: Path) -> bool:
    return not IGNORED_PARTS.intersection(path.relative_to(ROOT).parts)


def require_file(relative: str, minimum_bytes: int = 1) -> Path:
    path = ROOT / relative
    if not path.is_file():
        failures.append(f"missing required file: {relative}")
    elif path.stat().st_size < minimum_bytes:
        failures.append(
            f"file too small: {relative} ({path.stat().st_size} < {minimum_bytes} bytes)"
        )
    return path


required_files = {
    "README.md": 500,
    "AGENTS.md": 1000,
    "RULES.md": 800,
    "VERSION_2_REMEDIATION_REPORT.md": 1000,
    "docs/start-here/DECISIONS_LOCKED.md": 1500,
    "docs/architecture/document-pipeline.md": 4000,
    "docs/architecture/async-job-registry.json": 2000,
    "docs/architecture/courier-adapter-contract.md": 800,
    "docs/architecture/auth-realm-map.md": 1200,
    "docs/database/sql/010_core_schema.sql": 10000,
    "docs/database/sql/011_required_domain_tables.sql": 5000,
    "docs/database/sql/020_security_functions_and_rls.sql": 5000,
    "docs/database/sql/021_role_class_policies.sql": 10000,
    "docs/database/sql/022_remaining_role_class_policies.sql": 10000,
    "docs/design-system/tokens.json": 5000,
    "docs/design-system/components.md": 3000,
    "docs/design-system/reduced-motion-fallbacks.md": 1000,
    "tests/fixtures/seed_test_data.sql": 5000,
    ".agents/skills/maintainability-quality-gate/SKILL.md": 1500,
}
for relative, minimum in required_files.items():
    require_file(relative, minimum)

# Parse JSON files.
for path in ROOT.rglob("*.json"):
    if not is_repository_source(path):
        continue
    try:
        json.loads(path.read_text(encoding="utf-8"))
    except Exception as exc:
        failures.append(f"invalid JSON {path.relative_to(ROOT)}: {exc}")

# Parse workflow YAML files.
for path in (ROOT / ".github/workflows").glob("*.yml"):
    try:
        yaml.safe_load(path.read_text(encoding="utf-8"))
    except Exception as exc:
        failures.append(f"invalid workflow YAML {path.name}: {exc}")

required_workflows = {
    "blueprint.yml", "backend.yml", "frontend.yml", "e2e.yml",
    "security.yml", "container.yml", "deploy-staging.yml",
}
existing_workflows = {p.name for p in (ROOT / ".github/workflows").glob("*.yml")}
missing_workflows = required_workflows - existing_workflows
if missing_workflows:
    failures.append(f"missing CI workflows: {sorted(missing_workflows)}")


# Parse PostgreSQL migration syntax.
try:
    from pglast import parse_sql
except ImportError:
    failures.append("pglast is required for SQL syntax validation")
else:
    for path in sorted((ROOT / "docs/database/sql").glob("*.sql")):
        try:
            parse_sql(path.read_text(encoding="utf-8"))
        except Exception as exc:
            failures.append(f"invalid PostgreSQL syntax {path.name}: {exc}")

# Database table coverage.
sql_text = "\n".join(
    path.read_text(encoding="utf-8")
    for path in sorted((ROOT / "docs/database/sql").glob("*.sql"))
)
required_tables = {
    "org.organisations", "org.departments", "org.locations",
    "employee.employees", "case_mgmt.employment_snapshots",
    "workflow.workflow_definitions", "workflow.workflow_stages", "workflow.tasks",
    "approval.approval_requests", "approval.approval_steps",
    "compliance.compliance_requirements", "compliance.evidence_records",
    "compliance.exceptions", "document.documents", "document.document_versions",
    "document.document_access_log", "delivery.delivery_orders",
    "delivery.shipment_events", "platform.notifications_outbox",
    "audit.audit_events", "iam.identity_grants", "iam.delegations",
}
for table in sorted(required_tables):
    if not re.search(rf"CREATE TABLE\s+{re.escape(table)}\b", sql_text, re.I):
        failures.append(f"required table not defined: {table}")

# Ensure organisation_id exists in each explicitly tenant-owned table definition.
for table in sorted(required_tables - {"org.organisations"}):
    match = re.search(
        rf"CREATE TABLE\s+{re.escape(table)}\s*\((.*?)\n\);",
        sql_text,
        re.I | re.S,
    )
    if match and "organisation_id" not in match.group(1):
        failures.append(f"tenant table missing organisation_id: {table}")

# Concrete RLS and role classes.
for marker in (
    "CREATE POLICY",
    "app_security.is_internal_staff",
    "app_security.is_former_employee",
    "app_security.is_service_account",
    "FORCE ROW LEVEL SECURITY",
):
    if marker not in sql_text:
        failures.append(f"missing RLS marker: {marker}")

if sql_text.count("CREATE POLICY") < 70:
    failures.append(
        f"too few concrete RLS policies: {sql_text.count('CREATE POLICY')} (expected >=70)"
    )

# Jobs.
registry = json.loads(
    (ROOT / "docs/architecture/async-job-registry.json").read_text(encoding="utf-8")
)
jobs = {item["job_type"]: item for item in registry.get("jobs", [])}
required_jobs = {
    "generate_document", "encrypt_pdf", "send_notification",
    "create_courier_order", "reconcile_webhook", "close_case",
}
for job in required_jobs:
    item = jobs.get(job)
    if not item:
        failures.append(f"missing async job: {job}")
        continue
    for field in ("trigger", "payload_schema", "max_attempts", "compensation", "idempotency_key"):
        if field not in item or not item[field]:
            failures.append(f"job {job} missing field {field}")

# Courier contract.
courier = require_file(
    "packages/contracts/python/closureos_contracts/courier.py", 4000
).read_text(encoding="utf-8")
for method in ("create_order", "cancel_order", "get_status", "verify_webhook", "normalise_status"):
    if f"def {method}" not in courier:
        failures.append(f"courier adapter missing method: {method}")
if courier.count(' = "') < 25:
    failures.append("canonical courier status enum appears incomplete")

# Keycloak realms and required claims.
expected_realms = {
    "closureos-internal-realm.json": "closureos-internal",
    "closureos-former-realm.json": "closureos-former",
    "closureos-service-realm.json": "closureos-service",
}
for filename, realm_name in expected_realms.items():
    path = require_file(f"infra/keycloak/realms/{filename}", 1500)
    if path.exists():
        data = json.loads(path.read_text(encoding="utf-8"))
        if data.get("realm") != realm_name:
            failures.append(f"unexpected realm name in {filename}")
        text = path.read_text(encoding="utf-8")
        for claim in ("org_id", "principal_type", "roles"):
            if claim not in text:
                failures.append(f"{filename} missing claim mapper: {claim}")

# Design tokens.
tokens = json.loads((ROOT / "docs/design-system/tokens.json").read_text(encoding="utf-8"))
for key in ("color", "font", "typography", "space", "radius", "motion", "breakpoint"):
    if key not in tokens:
        failures.append(f"design tokens missing top-level key: {key}")
components = (ROOT / "docs/design-system/components.md").read_text(encoding="utf-8")
for component in (
    "CaseCard", "TaskRow", "StatusBadge", "ApprovalPanel",
    "DocumentDownload", "ShipmentTimeline",
):
    if component not in components:
        failures.append(f"component inventory missing: {component}")

# Non-empty test layers.
for layer in ("unit", "integration", "e2e", "contract", "performance", "security", "accessibility"):
    directory = ROOT / "tests" / layer
    files = [p for p in directory.rglob("*") if p.is_file() and p.name != ".gitkeep"]
    if not files:
        failures.append(f"test layer is empty: tests/{layer}")

# Runbooks need operational depth.
for name in (
    "on-call-and-escalation.md", "failed-document-generation.md",
    "courier-webhook-backlog.md", "suspected-unauthorised-document-access.md",
    "database-restore.md", "scheduler-failover.md", "dead-letter-jobs.md", "sla-breach.md",
):
    require_file(f"docs/runbooks/{name}", 700)

# Python syntax.
for path in ROOT.rglob("*.py"):
    if not is_repository_source(path):
        continue
    try:
        compile(path.read_text(encoding="utf-8"), str(path), "exec")
    except Exception as exc:
        failures.append(f"Python syntax error {path.relative_to(ROOT)}: {exc}")

# No empty implementation stubs.
for directory in (ROOT / "apps", ROOT / "tests", ROOT / ".github/workflows"):
    for marker in directory.rglob(".gitkeep"):
        failures.append(f"unexpected empty-folder marker: {marker.relative_to(ROOT)}")

if failures:
    print("Blueprint validation failed:")
    for failure in failures:
        print(f"- {failure}")
    sys.exit(1)

print(
    "Blueprint validation passed: complete schema, RLS, jobs, adapters, identity, "
    "document pipeline, design system, tests, CI and runbooks are present."
)
