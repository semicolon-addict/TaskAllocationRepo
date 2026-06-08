from app.core.config import Settings, get_settings


def test_settings_accept_environment_override(monkeypatch) -> None:
    monkeypatch.setenv("CLOSUREOS_ENVIRONMENT", "test")
    get_settings.cache_clear()
    settings = get_settings()
    assert settings.environment == "test"
    assert settings.oidc_audience == "closureos-api"
    get_settings.cache_clear()


def test_settings_reject_non_positive_readiness_timeout() -> None:
    try:
        Settings(readiness_timeout_seconds=0)
    except ValueError:
        pass
    else:
        raise AssertionError("expected validation error")
