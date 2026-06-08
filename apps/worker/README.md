# Durable Worker Reference

The worker includes a typed registry, failure taxonomy, deterministic jittered exponential backoff,
repository protocol and runner. Production claims use `FOR UPDATE SKIP LOCKED`, leases and heartbeats.
Terminal state and dead-letter copy update atomically.
