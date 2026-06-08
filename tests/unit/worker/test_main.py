from app.main import main


def test_worker_refuses_to_start_without_durable_adapter(monkeypatch) -> None:
    monkeypatch.delenv("CLOSUREOS_JOB_REPOSITORY_ADAPTER", raising=False)
    assert main() == 2


def test_worker_accepts_configured_adapter(monkeypatch) -> None:
    monkeypatch.setenv("CLOSUREOS_JOB_REPOSITORY_ADAPTER", "postgres")
    assert main() == 0
