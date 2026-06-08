import pytest

from app.job_types import JobType
from app.registry import JobRegistry


async def handler(payload):
    return None


def test_registry_registers_and_resolves_handler() -> None:
    registry = JobRegistry()
    registry.register(JobType.SEND_NOTIFICATION)(handler)
    assert registry.resolve(JobType.SEND_NOTIFICATION) is handler
    assert registry.registered_types() == frozenset({JobType.SEND_NOTIFICATION})


def test_registry_rejects_duplicate_and_missing_handler() -> None:
    registry = JobRegistry()
    registry.register(JobType.SEND_NOTIFICATION)(handler)
    with pytest.raises(ValueError):
        registry.register(JobType.SEND_NOTIFICATION)(handler)
    with pytest.raises(LookupError):
        registry.resolve(JobType.CLOSE_CASE)
