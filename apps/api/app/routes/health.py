from fastapi import APIRouter, Depends
from sqlalchemy import Engine, text

router = APIRouter(tags=["health"])


def get_engine() -> Engine:
    raise RuntimeError("database engine dependency is not configured")


@router.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@router.get("/ready")
def readiness(engine: Engine = Depends(get_engine)) -> dict[str, str]:
    with engine.connect() as connection:
        connection.execute(text("SELECT 1"))
    return {"status": "ready", "database": "ok"}
