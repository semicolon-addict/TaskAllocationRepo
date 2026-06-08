# Runbook: Scheduler Leader Failure

## Trigger

No leader heartbeat for 30 seconds, missed tick, or two instances claiming leadership.

## Actions

1. Verify PostgreSQL availability.
2. Identify the instance holding advisory lock using `pg_locks`.
3. If the connection is dead, allow PostgreSQL to release the session lock.
4. Standby should acquire within 20 seconds. Do not manually run two schedulers.
5. New leader scans missed deterministic schedule windows and expired job leases.
6. Verify idempotency keys prevent duplicate jobs.
7. Check `last_tick_started_at/completed_at` and enqueue lag.

If a stuck live session holds the lock, terminate it only with Database Owner approval after confirming
the process is unhealthy. Heartbeat rows alone do not prove leadership.

Escalate SEV-2 when no leader for 30 minutes or time-based compliance actions are missed.
