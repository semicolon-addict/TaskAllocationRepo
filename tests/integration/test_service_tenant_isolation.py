import psycopg


def test_service_account_is_tenant_scoped(database_url: str) -> None:
    with psycopg.connect(database_url) as connection:
        with connection.cursor() as cursor:
            cursor.execute("SET LOCAL ROLE closureos_app")
            cursor.execute(
                "SELECT set_config('app.organisation_id', %s, true)",
                ("10000000-0000-0000-0000-000000000001",),
            )
            cursor.execute(
                "SELECT set_config('app.user_id', %s, true)",
                ("20000000-0000-0000-0000-000000000004",),
            )
            cursor.execute("SELECT set_config('app.principal_type', 'service', true)")
            cursor.execute("SELECT set_config('app.employee_id', '', true)")
            cursor.execute("SELECT case_number FROM case_mgmt.separation_cases")
            assert cursor.fetchall() == [("CSE-2026-001",)]
