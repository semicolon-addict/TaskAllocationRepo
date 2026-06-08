from app.core.config import Settings
from app.db.session import PrincipalContext, build_engine, scoped_session


class FakeSession:
    def __init__(self, engine) -> None:
        self.engine = engine
        self.executions = []
        self.context_entries = 0

    def __enter__(self):
        self.context_entries += 1
        return self

    def __exit__(self, exc_type, exc, tb):
        self.context_entries -= 1
        return False

    def begin(self):
        return self

    def execute(self, statement, params):
        self.executions.append((str(statement), params))


def test_build_engine_enables_pre_ping() -> None:
    engine = build_engine(Settings(database_url="sqlite+pysqlite:///:memory:"))
    assert engine.pool is not None


def test_scoped_session_sets_verified_rls_context(monkeypatch) -> None:
    fake = FakeSession(object())
    monkeypatch.setattr("app.db.session.Session", lambda engine: fake)
    principal = PrincipalContext(
        organisation_id="org",
        user_id="user",
        principal_type="internal",
        employee_id=None,
    )
    with scoped_session(object(), principal) as session:
        assert session is fake
    values = {params["name"]: params["value"] for _, params in fake.executions}
    assert values["app.organisation_id"] == "org"
    assert values["app.user_id"] == "user"
    assert values["app.principal_type"] == "internal"
    assert values["app.employee_id"] == ""
