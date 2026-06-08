# Performance and Reliability Budgets

Measured in staging with production-like PostgreSQL indexes, 100,000 cases, 1 million tasks and
representative concurrency.

## HTTP

- health p95 ≤ 50 ms
- ordinary case read p95 ≤ 300 ms, p99 ≤ 750 ms
- filtered case queue p95 ≤ 750 ms, p99 ≤ 1.5 s
- create case command p95 ≤ 800 ms, p99 ≤ 2 s excluding external integrations
- approval command p95 ≤ 600 ms
- webhook persistence p95 ≤ 250 ms and p99 ≤ 500 ms
- protected-copy request acknowledgement p95 ≤ 500 ms

## Database

- no ordinary request query above 250 ms p95
- no unbounded sequence scan on tenant operational tables
- DB pool utilisation under 70% sustained and 85% burst
- migration lock acquisition timeout 5 seconds; long backfills are batched
- RLS overhead target under 20% versus equivalent tenant-filter query

## Workers

- outbox oldest age under 30 seconds normal, alert at 2 minutes
- job claim-to-start p95 under 10 seconds
- 95% of ≤10-page document renders under 30 seconds; p99 under 60 seconds
- protected copy under 20 seconds p95
- courier webhook normalized within 30 seconds p95
- scheduler heartbeat every 10 seconds; failover leader within 20 seconds p95
- critical dead-letter alert within 2 minutes

## Browser

- employee portal LCP ≤ 2.5 s p75 on representative 4G/mid-range device
- INP ≤ 200 ms p75
- CLS ≤ 0.1 p75
- route JS initial budget 250 KiB gzip for employee portal and 350 KiB internal portal
- no animation task over 50 ms on target device

## Availability and recovery

- initial monthly service objective 99.9%, excluding planned maintenance
- RPO 15 minutes maximum
- RTO 120 minutes maximum
- quarterly restore success 100%
