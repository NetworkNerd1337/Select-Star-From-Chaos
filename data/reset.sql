-- reset.sql — wipe the database and rebuild it from scratch.
--
-- Drops all five tables, then loads schema.sql and seed.sql.
-- Run from the repo root:
--   psql "$DATABASE_URL" -f data/reset.sql
-- Or simply run tools/reset-db.sh, which does the same thing
-- against the compose stack.
--
-- WARNING: this deletes all data, including any fixes you made
-- in the labs. That is the point — Lab 04 and the capstone both
-- start from a clean, messy database, and this is how you get
-- back there.

DROP TABLE IF EXISTS reviews     CASCADE;
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders      CASCADE;
DROP TABLE IF EXISTS products    CASCADE;
DROP TABLE IF EXISTS customers   CASCADE;

\i data/schema.sql
\i data/seed.sql
