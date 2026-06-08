# Migration Rules

Use meaningful Alembic revisions. Test zero-to-head and previous-to-head. Prefer expand/migrate/
contract. Avoid peak long rewrites. Add nullable, backfill in bounded restartable batches, then enforce
non-null. Build large indexes with safe methods. Separate unrelated changes. Review lock, duration,
data loss and forward/rollback recovery.
