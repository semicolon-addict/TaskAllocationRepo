# Runbook: PostgreSQL and Object Restore

## Preconditions

- Incident Commander and Database Owner approve target recovery time.
- External side effects are paused: courier creation, signing, notification and settlement import.
- Current logs, WAL position and object inventory are preserved.

## Restore

1. Create an isolated recovery environment in `ap-south-1`.
2. Restore RDS/PostgreSQL to the selected point-in-time.
3. Confirm migration revision and schema hashes.
4. Attach or restore the matching S3 object versions without public access.
5. Validate KMS access and object-version references.
6. Run integrity queries:
   - cases reference existing snapshots;
   - released versions reference existing objects/hashes;
   - copy events reference valid secrets or are expired;
   - shipment events reference shipments;
   - outbox/job states have valid leases;
   - audit rows are append-only.
7. Compare counts and sampled SHA-256 values against backup manifest.
8. Reclaim expired jobs but keep external effects disabled.
9. Reconcile payroll, signing and courier operations by stable idempotency/merchant reference.
10. Obtain approval before changing DNS/traffic.

## Resume

- start read-only/API health first;
- enable internal reads;
- enable worker queues one category at a time;
- enable external side effects last;
- monitor duplicate/conflict metrics.

## Abort criteria

Hash mismatch, missing released objects, unexplained tenant count difference, unknown migration, or
provider reconciliation ambiguity. Return to isolation and select a different recovery point.

Document actual RPO/RTO and corrective actions after every drill.
