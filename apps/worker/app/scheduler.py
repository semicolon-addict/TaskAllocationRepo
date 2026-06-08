import hashlib
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta


SCHEDULER_LOCK_KEY = 7_494_777_833_276_244_621


def schedule_window_key(schedule_name: str, instant: datetime, minutes: int = 5) -> str:
    if instant.tzinfo is None:
        raise ValueError("instant must be timezone-aware")
    utc = instant.astimezone(UTC)
    floored_minute = utc.minute - (utc.minute % minutes)
    window = utc.replace(minute=floored_minute, second=0, microsecond=0)
    return f"schedule:{schedule_name}:{window.isoformat()}"


def advisory_lock_key(name: str) -> int:
    digest = hashlib.sha256(name.encode()).digest()
    return int.from_bytes(digest[:8], "big", signed=True)


@dataclass(frozen=True)
class SchedulerPolicy:
    heartbeat_interval: timedelta = timedelta(seconds=10)
    stale_after: timedelta = timedelta(seconds=30)
    standby_retry: timedelta = timedelta(seconds=5)
    graceful_shutdown: timedelta = timedelta(seconds=20)
