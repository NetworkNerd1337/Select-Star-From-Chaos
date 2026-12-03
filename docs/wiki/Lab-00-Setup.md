# Lab 00 — Setup

Install Docker, launch Postgres, connect with psql, load the
seed data. About 45 minutes. Do this first — every other lab
assumes it.

## What you need

- Docker Desktop (macOS / Windows) or Docker Engine
  (Linux), current version.
- About 300 MB of disk for the Postgres image, and about
  100 MB for the database once seeded.
- A terminal. Everything in this series happens in one.

## Steps

**1. Clone the repository.**

```bash
git clone https://github.com/NetworkNerd1337/Select-Star-From-Chaos.git
cd Select-Star-From-Chaos
```

**2. Start the database.**

```bash
docker compose up -d
```

This pulls `postgres:18.7` on the first run (about 300 MB),
starts one container, and waits for it to become healthy.
The container listens on localhost only — nothing here is
reachable from your network.

**3. Check the environment.**

```bash
bash labs/00-setup/check-env.sh
```

Ten checks, all PASS/FAIL: Docker running, the image
present, the container up and healthy, `psql` installed,
the seed files present, and a working connection. All ten
must pass before you continue.

**4. Load the seed data.**

```bash
bash tools/reset-db.sh
```

Drops the five tables, loads the schema and the seed, and
runs `tools/check-db.sh`: 13 checks, all PASS. The database
is now 60 customers, 40 products, 100,002 orders, 250,005
order items, 404 reviews.

**5. Connect and look around.**

```bash
psql -h localhost -U chaos -d chaosdb
```

Password: `chaos`. Then `\dt` (the five tables) and
`\d customers` (the columns). Type `\q` to leave.

## The environment, in one paragraph

One container, one database (`chaosdb`), one user (`chaos`,
a superuser — fine for a lab on your laptop, never for
production). The data lives in a Docker volume called
`pgdata`, so it survives container restarts; `docker compose
down -v` is the only way to lose it, and `reset-db.sh` is
the way back.

## Check your work

- [ ] `check-env.sh` — 10 passed, 0 failed.
- [ ] `check-db.sh` — 13 passed, 0 failed.
- [ ] `\dt` lists all five tables.
- [ ] `SELECT count(*) FROM orders;` returns 100002.

The full lab README, with expected output and gotchas, is
in the repository at
[`labs/00-setup/README.md`](https://github.com/NetworkNerd1337/Select-Star-From-Chaos/blob/main/labs/00-setup/README.md).

**Next:** [Lab 01 — First Queries](Lab-01-First-Queries)
