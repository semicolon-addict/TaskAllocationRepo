from contextlib import contextmanager
from dataclasses import dataclass
from typing import Iterator

from sqlalchemy import Engine, create_engine, text
from sqlalchemy.orm import Session

from app.core.config import Settings


@dataclass(frozen=True)
class PrincipalContext:
    organisation_id: str
    user_id: str
    principal_type: str
    employee_id: str | None = None


def build_engine(settings: Settings) -> Engine:
    return create_engine(
        settings.database_url,
        pool_pre_ping=True,
        pool_recycle=1800,
        future=True,
    )


@contextmanager
def scoped_session(
    engine: Engine,
    principal: PrincipalContext,
) -> Iterator[Session]:
    # PrincipalContext must come from validated token claims and database identity mapping.
    with Session(engine) as session, session.begin():
        settings = {
            "app.organisation_id": principal.organisation_id,
            "app.user_id": principal.user_id,
            "app.principal_type": principal.principal_type,
            "app.employee_id": principal.employee_id or "",
        }
        for name, value in settings.items():
            session.execute(
                text("SELECT set_config(:name, :value, true)"),
                {"name": name, "value": value},
            )
        yield session
