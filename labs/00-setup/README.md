# Lab 00 — Setup

Install Docker, start Postgres, and load the bookstore database
that every lab in this series uses.

> **Purpose:** one database, eight labs. Everything after this
> lab assumes Postgres is running on your laptop with the Fern
> & Fable Books data in it — so first, prove the toolchain
> works, and know the three commands that show it.

| Time | Level | You need first |
| --- | --- | --- |
| About 45 minutes | Novice | A laptop, an internet connection for the one-time downloads |

## What you are building

One container, one database:

- **Docker** — the runtime. Everything in this series runs in
  containers on your laptop. No cloud account, no server.
- **Postgres 18.7** — the database, from the official
  `postgres` image. The labs pin 18.7; `docker-compose.yml`
  says so, and the image tag is the version.
- **chaosdb** — the database. One fictional online bookstore
  (Fern & Fable Books): customers, products, orders, order
  items, reviews. About 100,000 orders and 250,000 order items,
  plus a deliberate amount of mess — duplicates, NULLs, orphaned
  orders, bad ratings — that the later labs find and clean up.
  The mess is the point; do not "fix" it in this lab.
- **psql** — the Postgres client, on your laptop. Every lab
  talks to the database through psql.

```text
                docker compose up -d
                         |
                         v
              +---------------------+
              | chaos-postgres      |   postgres:18.7
              | database: chaosdb   |   localhost:5432
              | user: chaos         |
              +----------+----------+
                         |
              +----------+----------+
              | psql (your laptop)  |   psql -h localhost
              |   -U chaos -d chaosdb
              +---------------------+
```

The credentials are `chaos` / `chaos` / `chaosdb`. These are
**local lab credentials for a database on your own laptop**.
Never reuse them anywhere real, and never expose port 5432
beyond your own machine — the compose file binds it to
`127.0.0.1` only, on purpose.

## Steps

### 1. Install Docker

Follow the official instructions for your system:

- **Linux:** <https://docs.docker.com/engine/install/> — install
  Docker Engine and the Compose plugin.
- **macOS / Windows:** install Docker Desktop, then start it.

Prove it works:

```bash
docker run hello-world
```

Expect `Hello from Docker!`. If this fails, stop here — nothing
else in this lab works until Docker does. (Docker Desktop needs
to be running; on Linux, your user may need to be in the `docker`
group — log out and back in after adding it.)

### 2. Install psql

psql is the Postgres command-line client. You need it on your
laptop, not just inside the container.

- **Linux (Debian/Ubuntu):**
  ```bash
  sudo apt-get update
  sudo apt-get install -y postgresql-client
  ```
- **macOS:** `brew install libpq` and add it to your PATH
  (`brew link --force libpq`), or `brew install postgresql`.
- **Windows:** install PostgreSQL from
  <https://www.postgresql.org/download/windows/> and tick the
  command-line tools, or use WSL2 and the Linux steps.

Prove it:

```bash
psql --version
```

Expect `psql (PostgreSQL) 16.x` or newer. The client version
does not have to match the server version (18.7) — psql talks
to any server — but 16 or newer is recommended.

### 3. Clone the repo and start the database

```bash
git clone https://github.com/NetworkNerd1337/Select-Star-From-Chaos.git
cd Select-Star-From-Chaos
docker compose up -d
```

Expect:

```text
[+] Running 2/2
 ✔ Network select-star-from-chaos_default  Created
 ✔ Container chaos-postgres                Started
```

Check it is actually healthy, not just started:

```bash
docker compose ps
docker logs chaos-postgres --tail 5
```

The log's last line should say `database system is ready to
accept connections`. If the container keeps restarting, read
the logs — the usual cause is port 5432 already in use by a
local Postgres (stop it, or change the port mapping in
`docker-compose.yml`).

### 4. Load the schema and the seed data

The database starts empty. Load the tables, then the data:

```bash
export PGHOST=localhost PGUSER=chaos PGDATABASE=chaosdb PGPASSWORD=chaos
psql -f data/schema.sql
psql -f data/seed.sql
```

`schema.sql` creates the five tables. `seed.sql` fills them:
about 100,000 orders, about 250,000 order items, 60 customers,
40 products, 404 reviews. It takes a few seconds — most of it
is the order items. Both files print one line per statement
(`CREATE TABLE`, `INSERT 0 100000`, …). If psql prints an
`ERROR`, stop and read it; do not continue to the next step
with a half-loaded database. `bash tools/reset-db.sh` wipes
everything and starts over.

### 5. Connect and look around

```bash
psql
```

You are in. Try:

```sql
\dt
SELECT count(*) FROM customers;
SELECT count(*) FROM orders;
SELECT title, price FROM products ORDER BY price DESC LIMIT 5;
```

Expect `\dt` to list the five tables, `customers` to count 60,
`orders` to count 100002, and the most expensive product to be
`Cooking with Fire and Patience` at 31.00. Exit with `\q`.

A few psql habits that will save you all series:

- `\dt` — list tables. `\d customers` — describe a table
  (columns, types, constraints).
- Every SQL statement ends with `;`. Without it, psql waits.
- `psql` without arguments connects with the environment
  variables you exported above. If you open a new terminal,
  export them again — or put them in your shell profile.
- `psql -c "SELECT ..."` runs one command without entering
  the interactive prompt. The labs use both forms.

### 6. Run the environment check

```bash
bash labs/00-setup/check-env.sh
```

Expect `10 passed, 0 failed out of 10`. If anything fails,
the message says which check — fix that one thing and re-run.
Do not skip this: every later lab assumes these 10 pass.

### 7. See what "healthy" looks like

```bash
bash tools/check-db.sh
```

Expect `13 passed, 0 failed`. This is the same check the
later labs start with. It asserts the seeded row counts, so
after Lab 04's cleanup it will fail on purpose — that is how
you know the cleanup happened. Until then, green means the
database is exactly as the labs expect.

## Expected output

- `docker run hello-world` — `Hello from Docker!`
- `psql --version` — `psql (PostgreSQL) 16.x` or newer.
- `docker compose ps` — `chaos-postgres`, healthy, up.
- `\dt` — five tables: customers, products, orders,
  order_items, reviews.
- `SELECT count(*) FROM orders;` — 100002.
- `bash labs/00-setup/check-env.sh` — 10 passed, 0 failed.

## Check your work

- [ ] `docker --version` and `docker compose version` both print
      a version.
- [ ] `docker exec chaos-postgres pg_isready -U chaos -d chaosdb`
      prints `accepting connections`.
- [ ] `psql -c "SELECT 1;"` returns 1.
- [ ] `\dt` lists all five tables.
- [ ] `SELECT count(*) FROM customers;` returns 60.
- [ ] `bash labs/00-setup/check-env.sh` — 10 passed, 0 failed.
- [ ] `bash tools/check-db.sh` — 13 passed, 0 failed.

## Gotchas

- **Port 5432 already in use** is the most common failure. A
  Postgres installed directly on your laptop (not in Docker)
  already owns the port. Stop it (`sudo systemctl stop
  postgresql`) or change the port mapping in
  `docker-compose.yml` to `"127.0.0.1:5433:5432"` and set
  `PGPORT=5433` — but then every command in the labs needs the
  same change, so stopping the local Postgres is simpler.
- **Docker Desktop not running** (macOS/Windows) shows up as
  `Cannot connect to the Docker daemon`. Start Docker Desktop
  and wait for the whale icon to stop animating.
- **`psql: command not found`** means the client is not
  installed or not on your PATH. On macOS with `libpq`, run
  `brew link --force libpq` and open a new terminal.
- **The seed looks like it did nothing** — check you ran it
  against the right database. `psql -f data/seed.sql` without
  the environment variables connects to your system user and
  the `postgres` database (or fails). Export the four variables
  first, every terminal, every time.
- **Windows line endings** in `check-env.sh` will break it
  (`$'\r': command not found`). If you edited a script on
  Windows, run `dos2unix` on it, or clone with
  `core.autocrlf=input`.
