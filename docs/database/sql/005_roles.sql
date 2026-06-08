DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'closureos_owner') THEN
    CREATE ROLE closureos_owner NOLOGIN;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'closureos_migration') THEN
    CREATE ROLE closureos_migration NOLOGIN;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'closureos_app') THEN
    CREATE ROLE closureos_app NOLOGIN NOSUPERUSER NOBYPASSRLS;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'closureos_worker') THEN
    CREATE ROLE closureos_worker NOLOGIN NOSUPERUSER NOBYPASSRLS;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'closureos_reporting') THEN
    CREATE ROLE closureos_reporting NOLOGIN NOSUPERUSER NOBYPASSRLS;
  END IF;
END
$$;
