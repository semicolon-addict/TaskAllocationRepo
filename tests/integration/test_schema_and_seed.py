import psycopg


def test_seed_contains_two_tenants(database_url: str) -> None:
    with psycopg.connect(database_url) as connection:
        with connection.cursor() as cursor:
            cursor.execute("SELECT count(*) FROM org.organisations")
            assert cursor.fetchone()[0] == 2
            cursor.execute("SELECT name FROM org.organisations WHERE code = 'DEMO'")
            assert cursor.fetchone()[0] == "Demo Company Pvt Ltd"
            cursor.execute(
                "SELECT primary_email FROM iam.users WHERE display_name = 'Demo Admin'"
            )
            assert cursor.fetchone()[0] == "demo.admin@demo-company.test"
            cursor.execute("SELECT count(*) FROM case_mgmt.separation_cases")
            assert cursor.fetchone()[0] == 2
            cursor.execute("SELECT count(*) FROM delivery.shipment_events")
            assert cursor.fetchone()[0] == 4
