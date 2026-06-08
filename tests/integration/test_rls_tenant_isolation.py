import psycopg
import pytest


def _set_context(cursor, *, org: str, user: str, principal: str, employee: str = "") -> None:
    cursor.execute("SET LOCAL ROLE closureos_app")
    cursor.execute("SELECT set_config('app.organisation_id', %s, true)", (org,))
    cursor.execute("SELECT set_config('app.user_id', %s, true)", (user,))
    cursor.execute("SELECT set_config('app.principal_type', %s, true)", (principal,))
    cursor.execute("SELECT set_config('app.employee_id', %s, true)", (employee,))


def test_internal_user_cannot_read_other_tenant_case(database_url: str) -> None:
    with psycopg.connect(database_url) as connection:
        with connection.cursor() as cursor:
            _set_context(
                cursor,
                org="10000000-0000-0000-0000-000000000001",
                user="20000000-0000-0000-0000-000000000001",
                principal="internal",
            )
            cursor.execute("SELECT case_number FROM case_mgmt.separation_cases ORDER BY case_number")
            assert cursor.fetchall() == [("CSE-2026-001",)]


def test_former_employee_reads_only_own_case(database_url: str) -> None:
    with psycopg.connect(database_url) as connection:
        with connection.cursor() as cursor:
            _set_context(
                cursor,
                org="10000000-0000-0000-0000-000000000001",
                user="20000000-0000-0000-0000-000000000002",
                principal="former_employee",
                employee="30000000-0000-0000-0000-000000000001",
            )
            cursor.execute("SELECT case_number FROM case_mgmt.separation_cases")
            assert cursor.fetchall() == [("CSE-2026-001",)]


def test_cross_tenant_insert_is_denied(database_url: str) -> None:
    with psycopg.connect(database_url) as connection:
        with connection.cursor() as cursor:
            _set_context(
                cursor,
                org="10000000-0000-0000-0000-000000000001",
                user="20000000-0000-0000-0000-000000000001",
                principal="internal",
            )
            with pytest.raises(psycopg.errors.InsufficientPrivilege):
                cursor.execute(
                    """
                    INSERT INTO case_mgmt.separation_cases
                    (organisation_id, case_number, employee_id, employment_snapshot_id,
                     separation_type, last_working_date, status, classification, created_by)
                    VALUES
                    ('10000000-0000-0000-0000-000000000002','ILLEGAL-CROSS-TENANT',
                     '30000000-0000-0000-0000-000000000002',
                     '31000000-0000-0000-0000-000000000002',
                     'VOLUNTARY','2026-06-01','DRAFT','CONFIDENTIAL',
                     '20000000-0000-0000-0000-000000000001')
                    """
                )
