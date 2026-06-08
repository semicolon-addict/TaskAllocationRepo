# Scheduler Leader Lock, Heartbeat and Failover

## Lock

The scheduler uses a **dedicated PostgreSQL connection** and a fixed 64-bit advisory-lock key derived
from `closureos:scheduler:v1`.

```sql
SELECT pg_try_advisory_lock(7494777833276244621);
```

The connection must remain open for leadership. Connection loss releases the lock automatically.

## Heartbeat

- Leader updates `platform.scheduler_heartbeats` every 10 seconds.
- Readiness is false if the leader cannot write a heartbeat for 30 seconds.
- `last_tick_started_at`, `last_tick_completed_at` and redacted error are persisted.
- A non-leader instance remains healthy but not ready as scheduler leader.

## Failover

- Standby attempts the advisory lock every 5 seconds with ±20% jitter.
- After the leader connection dies, the first standby obtaining the lock becomes leader.
- Scheduled ticks use deterministic window keys such as
  `schedule:evaluate-due:2026-06-05T12:05Z`.
- Overlapping or replayed ticks are harmless because produced jobs have deterministic idempotency keys.
- A new leader first scans expired job leases and missed schedule windows before normal ticking.
- Wall-clock work uses UTC and a database `now()` reference to reduce process-clock drift.

## Split-brain protection

Only the dedicated connection holding the advisory lock may enqueue scheduled ticks. Heartbeat rows
are observability, not the locking mechanism.

## Shutdown

Stop creating ticks, finish/commit current enqueue transaction, mark heartbeat non-leader and release
the advisory lock. A 20-second graceful timeout is the default.
