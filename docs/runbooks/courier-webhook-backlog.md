# Runbook: Courier Webhook Backlog or Drift

## Trigger

- oldest RECEIVED webhook >2 minutes;
- failed/quarantined count spikes;
- provider and canonical status disagree;
- delivered shipment lacks proof after contracted interval.

## Containment

1. Keep ingest endpoint accepting and persisting valid events if storage is healthy.
2. Do not disable deduplication or force status changes.
3. Pause employee terminal-state notifications if terminal verification is uncertain.
4. Preserve raw sanitized payload, verification level and provider request IDs.

## Diagnosis

- worker availability and DB pool;
- expired leases and dead letters;
- provider status mapping version;
- webhook path/header secret and WAF allowlist;
- provider API health/quota;
- unknown status or out-of-order event;
- shipment lookup by merchant reference/AWB;
- clock or event-time parsing.

## Recovery

1. Restore worker capacity and reclaim expired leases.
2. Process valid events by received order while transition logic uses provider event time.
3. Unknown statuses remain `UNKNOWN` and open a mapping exception.
4. Run authenticated provider reconciliation for every shipment older than the threshold.
5. Append reconciliation events; never edit original events.
6. Confirm terminal states through provider API if webhook verification was not STRONG.
7. Fetch/store proof of delivery and release paused notifications.

## Validation

- inbox oldest age <30 seconds;
- no status regression after Delivered/Returned/Cancelled;
- duplicate payload hashes did not create duplicate canonical events;
- reconciliation report has zero unexplained drift;
- employee tracking matches canonical state.

Escalate SEV-2 if backlog exceeds 30 minutes or provider-wide drift exists; SEV-1 if a wrong recipient,
lost sensitive package or false delivered state is suspected.
