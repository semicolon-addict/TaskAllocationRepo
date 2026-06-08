import os
from pathlib import Path

import psycopg
import pytest


ROOT = Path(__file__).resolve().parents[2]
DATABASE_URL = os.environ.get("CLOSUREOS_TEST_DATABASE_URL")


@pytest.fixture(scope="session")
def database_url() -> str:
    if not DATABASE_URL:
        pytest.skip("CLOSUREOS_TEST_DATABASE_URL is required")
    return DATABASE_URL


@pytest.fixture(scope="session", autouse=True)
def migrated_database(database_url: str) -> None:
    sql_dir = ROOT / "docs/database" / "sql"
    files = sorted(sql_dir.glob("*.sql"))
    with psycopg.connect(database_url, autocommit=True) as connection:
        with connection.cursor() as cursor:
            cursor.execute(
                "DROP SCHEMA IF EXISTS app_security, org, iam, employee, case_mgmt, workflow, "
                "approval, compliance, document, delivery, integration, audit, platform CASCADE"
            )
            for path in files:
                cursor.execute(path.read_text(encoding="utf-8"))
            cursor.execute((ROOT / "tests/fixtures/seed_test_data.sql").read_text(encoding="utf-8"))
