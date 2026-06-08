# Validation Report

Validated in the artifact-generation environment on 2026-06-05.

## Passed

- Blueprint structural and completeness validator
- PostgreSQL syntax parse for all 15 migration SQL files using `pglast`
- JSON parsing for all realm, token and registry files
- YAML parsing for all GitHub Actions workflows
- Python source compilation in memory
- Ruff checks for API, worker and unit-test sources
- Strict mypy checks for API and worker sources
- Maintainability/anti-AI-slop quality gate
- API unit tests: **13 passed**, **97.81% coverage**
- Worker unit tests: **23 passed**, **94.51% coverage**
- Contract and security policy tests: **9 passed**
- Both Python coverage gates exceeded the required 80%
- ZIP integrity test is executed during packaging

## Defined but not executed in this environment

- PostgreSQL integration and RLS tests require a running PostgreSQL 17 instance. The CI workflow
  provisions a real PostgreSQL service and runs schema application, seed fixtures, tenant isolation
  and snapshot immutability tests.
- Frontend lint/type/unit/build could not execute because the artifact environment could not download
  pnpm packages from the public registry. The complete workspace and CI workflow are included.
- Playwright staging case-creation and accessibility smoke require deployed staging URLs and a scoped
  test access token.
- Container builds require a Docker daemon, unavailable in the artifact environment.
- Provider sandbox tests require approved Shiprocket, Delhivery and Leegality test credentials.

No claim is made that an unexecuted check passed.
