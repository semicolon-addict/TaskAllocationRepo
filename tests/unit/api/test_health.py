import pytest

from app.routes.health import get_engine, health, readiness


class FakeConnection:
    def __init__(self) -> None:
        self.executed = False

    def __enter__(self):
        return self

    def __exit__(self, exc_type, exc, tb):
        return False

    def execute(self, statement):
        self.executed = True


class FakeEngine:
    def __init__(self) -> None:
        self.connection = FakeConnection()

    def connect(self):
        return self.connection


def test_health_is_process_only() -> None:
    assert health() == {"status": "ok"}


def test_readiness_executes_database_probe() -> None:
    engine = FakeEngine()
    assert readiness(engine) == {"status": "ready", "database": "ok"}
    assert engine.connection.executed


def test_unconfigured_engine_dependency_fails_closed() -> None:
    with pytest.raises(RuntimeError):
        get_engine()
