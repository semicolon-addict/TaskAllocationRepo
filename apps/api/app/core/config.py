from functools import lru_cache
from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_prefix="CLOSUREOS_",
        extra="ignore",
        case_sensitive=False,
    )

    environment: str = Field(default="development")
    service_name: str = Field(default="closureos-api")
    database_url: str = Field(
        default="postgresql+psycopg://closureos:change-me@localhost:5432/closureos"
    )
    log_level: str = Field(default="INFO")
    internal_oidc_issuer: str = Field(default="http://localhost:8080/realms/closureos-internal")
    former_employee_oidc_issuer: str = Field(
        default="http://localhost:8080/realms/closureos-former"
    )
    service_oidc_issuer: str = Field(default="http://localhost:8080/realms/closureos-service")
    oidc_audience: str = Field(default="closureos-api")
    readiness_timeout_seconds: float = Field(default=2.0, gt=0)


@lru_cache
def get_settings() -> Settings:
    return Settings()
