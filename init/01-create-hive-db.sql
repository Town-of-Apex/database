-- Per-app database initialization for HIVE (guzm0/hive-platform).
--
-- This script runs ONCE, on first container start against an empty data
-- directory. It is idempotent for safety (each statement guards with IF NOT EXISTS
-- or DO-block existence checks) so re-running it on an already-initialized
-- volume is a no-op.
--
-- HIVE owns the `hive` database and connects as the `hive_app` role.
-- Per the org convention, each Apex internal app gets its own database in
-- this shared Postgres instance; cross-app access happens only through
-- documented APIs, never direct DB joins.

-- 1) Application role
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'hive_app') THEN
        CREATE ROLE hive_app WITH LOGIN PASSWORD 'hive_app';
    END IF;
END
$$;

-- 2) Application database (owned by hive_app)
SELECT 'CREATE DATABASE hive OWNER hive_app'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'hive')\gexec

-- 3) Grants
GRANT ALL PRIVILEGES ON DATABASE hive TO hive_app;
