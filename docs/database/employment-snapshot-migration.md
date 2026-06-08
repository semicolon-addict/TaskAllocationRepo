# Employment Snapshot and Immutable Record Migration

## Invariant

A separation case always points to one immutable snapshot that represents the employee information and
policy basis used when the case was initiated. Current HRMS changes never rewrite that historical
basis.

## New-case behaviour

1. Read the current employee and employment records inside the case-creation transaction.
2. Canonicalise selected fields in deterministic JSON.
3. Calculate SHA-256 over canonical JSON.
4. Insert `case_mgmt.employment_snapshots`.
5. Insert the separation case referencing that snapshot.
6. Insert audit and outbox events.
7. Commit together.

## Correction behaviour

Do not update the snapshot. Insert a new snapshot with:

- `supersedes_snapshot_id` pointing to the old snapshot;
- corrected canonical payload and hash;
- reason;
- actor and time.

A controlled `CorrectCaseSnapshot` command updates the case foreign key only when policy allows it,
increments the case row version and writes an audit event containing both snapshot IDs. A released
document remains linked to the snapshot/input used to generate it.

## Migration for pre-existing cases

Use expand → backfill → enforce → contract.

### Expand

1. Add snapshot table and nullable `employment_snapshot_id` to cases.
2. Deploy application that writes snapshots for new cases but can read legacy cases.
3. Add metrics for legacy rows.

### Backfill

1. Claim cases in deterministic batches of 500 using `FOR UPDATE SKIP LOCKED`.
2. Read historical source data from the best available record.
3. Insert one snapshot per legacy case; never share a mutable snapshot.
4. Store `captured_from='LEGACY_BACKFILL'`, schema version and source hash.
5. Set the case foreign key in the same batch transaction.
6. Record a migration audit event.
7. Persist batch checkpoints and counts.
8. Restart safely after interruption.

### Verification

- zero cases with null snapshot;
- snapshot count equals migrated case count;
- source hashes are non-null and valid hex;
- organisation IDs match;
- no duplicate case-to-snapshot assignment;
- sampled fields match archived HR data;
- RLS and immutability trigger pass tests.

### Enforce

Set `employment_snapshot_id` NOT NULL and add the foreign key after verification.

### Contract

Remove legacy read fallback only after one release and operational sign-off.

## Schema evolution

Add `schema_version`. Readers map old versions without rewriting them. New fields are optional for old
snapshots. Historical normalisation jobs may create superseding snapshots only when a business
correction is required; they do not mutate old rows.

## Emergency migration override

The trigger allows mutation only when both conditions are true:

- the session explicitly sets `app.allow_snapshot_migration=true`;
- the database user is a member of `closureos_migration`.

Every use requires an approved change record, backup, bounded transaction and post-migration hash
verification.
