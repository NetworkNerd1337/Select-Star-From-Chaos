-- roles.sql — Lab 06: least privilege.
--
-- Run it as chaos (the superuser):  psql -f labs/06-backups-users-and-safety/roles.sql
-- Creates two login roles and grants each exactly what it
-- needs — nothing more.
--
--   shop_read  — can read everything, change nothing.
--                 The reporting / dashboard user.
--   shop_write — can read and change rows, but cannot change
--                 the schema (no DROP, no ALTER, no TRUNCATE
--                 beyond what DELETE allows, no CREATE).
--
-- The passwords below are LAB passwords for a database on
-- your own laptop. Never reuse them anywhere real, and never
-- put real credentials in a repo.
--
-- To test a role, connect as that role:
--   psql -h localhost -U shop_read -d chaosdb
-- and try to break things. Lab 06 step 5 walks through it.

-- Idempotent: safe to run twice (for example, after a
-- reset). The GRANTs below are naturally idempotent.
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'shop_read') THEN
        CREATE ROLE shop_read LOGIN PASSWORD 'shop-read';
    END IF;
    IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'shop_write') THEN
        CREATE ROLE shop_write LOGIN PASSWORD 'shop-write';
    END IF;
END
$$;

-- Read-only: SELECT on every current table...
GRANT SELECT ON ALL TABLES IN SCHEMA public TO shop_read;

-- ...and on every table created in the future.
ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT SELECT ON TABLES TO shop_read;

-- Write: read plus INSERT / UPDATE / DELETE on every table.
-- Deliberately NOT: DROP, ALTER, CREATE, TRUNCATE (TRUNCATE
-- needs ownership), or anything on the schema itself.
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO shop_write;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO shop_write;
