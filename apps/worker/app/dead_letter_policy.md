# Dead-Letter Handling

A job enters `DEAD_LETTER` after exhausting attempts, on Validation/Authentication/Security/Permanent
failure, or explicit quarantine. The durable-job state and `dead_letter_jobs` record commit together.

Operator actions:

- **Retry:** after correcting cause; create a new job linked to the original.
- **Resolve:** no replay is required; record reason.
- **Cancel:** business owner cancels the intended side effect.
- **Incident:** cross-tenant, document release, security or lost-delivery failures escalate.

Never silently delete dead letters. Alert immediately for critical jobs or when the oldest open dead
letter exceeds 15 minutes.
