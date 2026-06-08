import psycopg
import pytest


def test_employment_snapshot_cannot_be_updated(database_url: str) -> None:
    with psycopg.connect(database_url) as connection:
        with connection.cursor() as cursor:
            with pytest.raises(psycopg.errors.ObjectNotInPrerequisiteState):
                cursor.execute(
                    """
                    UPDATE case_mgmt.employment_snapshots
                    SET full_name = 'Mutated'
                    WHERE id = '31000000-0000-0000-0000-000000000001'
                    """
                )
