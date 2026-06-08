from fastapi.testclient import TestClient

import app.main as main_module


class FakeConnection:
    def __enter__(self):
        return self

    def __exit__(self, exc_type, exc, tb):
        return False

    def execute(self, statement):
        return None


class FakeEngine:
    def connect(self):
        return FakeConnection()


def test_app_adds_request_and_correlation_headers(monkeypatch) -> None:
    monkeypatch.setattr(main_module, "build_engine", lambda settings: FakeEngine())
    app = main_module.create_app()
    client = TestClient(app)
    response = client.get("/health")
    assert response.status_code == 200
    assert response.headers["x-request-id"]
    assert response.headers["x-correlation-id"]


def test_unexpected_error_uses_stable_redacted_contract(monkeypatch) -> None:
    monkeypatch.setattr(main_module, "build_engine", lambda settings: FakeEngine())
    app = main_module.create_app()

    @app.get("/boom")
    def boom():
        raise RuntimeError("secret detail")

    client = TestClient(app, raise_server_exceptions=False)
    response = client.get("/boom", headers={"x-request-id": "request-1"})
    assert response.status_code == 500
    assert response.json()["code"] == "INTERNAL_ERROR"
    assert "secret detail" not in response.text
