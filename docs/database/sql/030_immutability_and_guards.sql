-- Employment snapshots are append-only. Corrections create a new row that supersedes the old row.
CREATE OR REPLACE FUNCTION case_mgmt.reject_snapshot_mutation()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF current_setting('app.allow_snapshot_migration', true) = 'true'
     AND pg_has_role(current_user, 'closureos_migration', 'MEMBER') THEN
    RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
  END IF;

  RAISE EXCEPTION 'employment snapshots are immutable; insert a superseding snapshot'
    USING ERRCODE = '55000';
END;
$$;

DROP TRIGGER IF EXISTS trg_snapshot_immutable ON case_mgmt.employment_snapshots;
CREATE TRIGGER trg_snapshot_immutable
BEFORE UPDATE OR DELETE ON case_mgmt.employment_snapshots
FOR EACH ROW EXECUTE FUNCTION case_mgmt.reject_snapshot_mutation();

-- Released document versions are immutable except a controlled status transition to SUPERSEDED/REVOKED.
CREATE OR REPLACE FUNCTION document.guard_released_version()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF OLD.status = 'RELEASED' THEN
    IF NEW.status NOT IN ('SUPERSEDED','REVOKED')
       OR NEW.object_key IS DISTINCT FROM OLD.object_key
       OR NEW.object_version_id IS DISTINCT FROM OLD.object_version_id
       OR NEW.sha256 IS DISTINCT FROM OLD.sha256
       OR NEW.size_bytes IS DISTINCT FROM OLD.size_bytes THEN
      RAISE EXCEPTION 'released document content is immutable'
        USING ERRCODE = '55000';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_document_release_guard ON document.document_versions;
CREATE TRIGGER trg_document_release_guard
BEFORE UPDATE ON document.document_versions
FOR EACH ROW EXECUTE FUNCTION document.guard_released_version();

-- Audit is append-only at the database layer.
CREATE OR REPLACE FUNCTION audit.reject_mutation()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  RAISE EXCEPTION 'audit events are append-only' USING ERRCODE = '55000';
END;
$$;

DROP TRIGGER IF EXISTS trg_audit_append_only ON audit.audit_events;
CREATE TRIGGER trg_audit_append_only
BEFORE UPDATE OR DELETE ON audit.audit_events
FOR EACH ROW EXECUTE FUNCTION audit.reject_mutation();
