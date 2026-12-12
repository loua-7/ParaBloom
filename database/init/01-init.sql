-- ParaBloom database bootstrap.
-- The official postgres image already creates POSTGRES_DB with UTF8 encoding;
-- this script only fails fast when the cluster was configured differently.
-- Accented French data is stored as UTF-8 (see database/README.md).
DO $$
BEGIN
  IF current_setting('server_encoding') <> 'UTF8' THEN
    RAISE EXCEPTION 'La base parabloom_db doit etre encodee en UTF8 (actuel: %)',
      current_setting('server_encoding');
  END IF;
END
$$;

-- Timestamps are stored in UTC; the API serialises them as ISO-8601 instants.
ALTER DATABASE parabloom_db SET timezone TO 'UTC';

COMMENT ON DATABASE parabloom_db IS 'ParaBloom - schema managed by Flyway (backend/src/main/resources/db/migration)';
