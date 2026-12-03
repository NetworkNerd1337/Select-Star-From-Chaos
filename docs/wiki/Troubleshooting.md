# Troubleshooting

What breaks, and why. Every entry here is a failure mode
that was observed during the build or is documented in the
lab READMEs — nothing speculative.

## The container will not start

**`docker compose up -d` fails, or the container exits.**

- Docker is not running. Start Docker Desktop (macOS /
  Windows) or the Docker service (Linux), then try again.
- Port 5432 is already in use — usually a local Postgres
  installed on the machine. Stop it, or change the port
  mapping in `docker-compose.yml` (and the connection
  details everywhere else).
- The `pgdata` volume is corrupt from an interrupted run.
  `docker compose down -v` removes it; `docker compose up
  -d` recreates it. Then reload the seed.

## `psql: command not found`

psql ships with the Postgres client package, but some
minimal installs omit it. Install `postgresql-client`
(Linux: `sudo apt install postgresql-client`; macOS:
`brew install postgresql`). The labs need psql, not just
Docker — it is the tool you work in.

## `password authentication failed for user "chaos"`

The password is `chaos`. If you changed it in
`docker-compose.yml`, use the password you set — and note
that `reset-db.sh`, `check-db.sh`, and the lab scripts all
read `PGPASSWORD` from the environment, defaulting to
`chaos`.

## `check-env.sh` fails on the Docker checks

Docker is installed but the daemon is not running, or the
`postgres:18.7` image has not been pulled yet. Start Docker
and run `docker pull postgres:18.7` once, then re-run the
script. If the container is up but not healthy, wait 30
seconds — Postgres takes a moment on first start — and
check `docker compose logs postgres`.

## `relation "orders" does not exist`

The seed has not been loaded, or was loaded into a
different database. Run `bash tools/reset-db.sh` and check
that `check-db.sh` reports 13 passed. Make sure you are
connected to `chaosdb`, not to `postgres` (the default
maintenance database).

## `WHERE email = NULL` returns nothing

That is correct SQL behaviour, not a bug: `NULL` is not a
value, so `= NULL` is never true. Use `WHERE email IS NULL`.
Lab 01 explains it; Lab 04 comes back to it.

## The counts do not match the README

- If you ran Lab 04, the counts changed on purpose:
  customers 60 → 59, reviews 404 → 402, orphans 2 → 0.
  `check-db.sh` checks the seed's counts, so it will report
  failures after Lab 04 — the Lab 04 README says so, and
  the failures are the proof the cleanup worked.
- If you did not run Lab 04 and the counts still differ,
  the database is not the clean seed. Run
  `bash tools/reset-db.sh`.

## A query hangs

A query with a bad join or a missing index can run for a
long time — during the build, a correlated wrong-totals
check ran 7+ minutes before being terminated. Press
Ctrl-C in psql to cancel the running query (the connection
stays open). Then add a statement timeout
(`SET statement_timeout = '30s';`) before experimenting,
and rewrite the query as a JOIN-based aggregate instead of
a correlated subquery. Lab 05 documents the nested-loop
gotcha in detail.

## `pg_restore` fails with "already exists"

`pg_restore` into a database that already has the tables
fails. That is why `restore.sh` drops and recreates the
database first — use the script instead of calling
`pg_restore` directly on the live database.

## `verify.sh` fails on one check

Read the check that failed — it names the fault. Do not
edit `verify.sh` to make it pass; the checks are the
incident's definition of done. If the database is beyond
repair, `bash tools/reset-db.sh` gets you back to the seed,
and the capstone README tells you how to re-run the
incident.

## `docker compose up` was never tested on this machine

Honest note, also in `VERIFICATION.md`: the build machine
could not run a Docker daemon, so the compose path was
verified from the Docker Hub API and the Postgres
documentation, and the SQL was validated against a local
Postgres 16 and in CI against a real `postgres:18.7`
service container. If `docker compose up -d` does not work
for you, that is a real bug — please open an issue.

**Next:** [Contributing](Contributing)
