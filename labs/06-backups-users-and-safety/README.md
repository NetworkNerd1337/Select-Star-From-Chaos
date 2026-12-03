# Lab 06 — Backups, Users, and Safety

The day something gets deleted. Take the backup first,
break it on purpose, and bring it back.

> **Purpose:** backups and permissions are the two things
> nobody cares about until the day they need them. This lab
> is that day, scheduled: you will delete a table, restore it
> from a backup you took yourself, and prove the restore
> worked — and then you will lock the doors so the next
> accident needs permission it does not have.

| Time | Level | You need first |
| --- | --- | --- |
| About 60 minutes | Intermediate | Lab 04 — you know what is in the data; Lab 00 — the database up |

## What you are protecting

The same Fern & Fable database. By now it holds 100,002
orders of real (fictional) business history. If it vanished,
the monthly revenue from Lab 03, the cleanup from Lab 04,
and the indexes from Lab 05 would all have to be rebuilt
from nothing. The backup is what stands between "a bad
afternoon" and "the business is gone".

## Steps

### 1. Take a backup

```bash
bash labs/06-backups-users-and-safety/backup.sh
```

Expect a file like `backups/chaosdb-20261203-143022.dump`,
about 3 MB. It is a custom-format dump (`pg_dump -Fc`):
compressed, and restorable one table at a time if you ever
need to. Look inside it without restoring:

```bash
pg_restore -l backups/chaosdb-*.dump | head -20
```

The listing shows the tables, the data, and the constraints
— including any Lab 04 added. The backup contains the schema
and the data. It does **not** contain the roles from step 5
(users live in the system catalogs, not in a database dump) —
if the whole server died, you would recreate the roles from
`roles.sql`. Write that down somewhere the backup lives.

### 2. Write down what "whole" looks like

```sql
SELECT count(*) FROM reviews;
SELECT count(*) FROM orders;
```

Expect 404 and 100,002 — unless you did Lab 04, in which
case reviews is 402. Write the numbers down. The restore in
step 4 is only proven if the numbers after match the numbers
before, and "before" is a number you recorded, not a number
you remember.

### 3. The accident

```sql
DROP TABLE reviews;
```

Yes, really. Then prove it is gone:

```sql
\dt
SELECT count(*) FROM reviews;
```

`\dt` no longer lists `reviews`, and the SELECT fails with
`relation "reviews" does not exist`. That error is the
whole point of the lab: it is what a real accident looks
like, and it is not subtle. There is no undo. There is no
recycle bin. There is only the backup from step 1.

If your hands are shaking, good — that is the correct
emotional response to DROP TABLE, and it is why step 1 came
first.

### 4. Restore it

```bash
bash labs/06-backups-users-and-safety/restore.sh backups/chaosdb-*.dump
```

(Use the actual filename from step 1, not the glob, if you
have more than one backup.) The script drops the database,
recreates it empty, and loads the dump. Then it runs
`tools/check-db.sh` for you. Compare the counts with the
numbers from step 2 — they must match exactly. If they do,
the restore worked. If they do not, do not improvise: run
`bash tools/reset-db.sh` to get back to the seed, and read
the restore output for the error.

**A backup you have never restored is a rumour, not a
backup.** You have now restored one. That is the entire lab,
really — everything else is commentary.

### 5. Least privilege: two new users

```bash
psql -f labs/06-backups-users-and-safety/roles.sql
```

This creates two login roles (passwords are in the file, and
they are lab passwords for a local database — never reuse
them):

- `shop_read` — SELECT on everything, change nothing. The
  reporting user.
- `shop_write` — SELECT, INSERT, UPDATE, DELETE. The
  application user. Deliberately no DROP, ALTER, or CREATE.

Test them (psql will prompt for a password — the passwords
are `shop-read` and `shop-write`, as written in
`roles.sql`):

```bash
psql -h localhost -U shop_read -d chaosdb -c "SELECT count(*) FROM reviews;"
psql -h localhost -U shop_read -d chaosdb -c "DELETE FROM reviews WHERE review_id = 1;"
```

The SELECT works (404, or 402). The DELETE fails with
`ERROR: permission denied for table reviews`. That error is
the feature: the reporting user cannot delete data, no
matter what query it runs.

```bash
psql -h localhost -U shop_write -d chaosdb -c "UPDATE products SET stock = stock WHERE product_id = 1;"
psql -h localhost -U shop_write -d chaosdb -c "DROP TABLE reviews;"
```

The UPDATE works (it changes nothing — it sets stock to
itself). The DROP fails: `must be owner of table reviews`.
`shop_write` can change rows but cannot change the schema.
If the application account is ever compromised, the attacker
gets the rows, not the database.

### 6. Transactions: the undo button that exists

```sql
BEGIN;
UPDATE products SET stock = 0 WHERE product_id = 1;
SELECT product_id, stock FROM products WHERE product_id = 1;
ROLLBACK;
SELECT product_id, stock FROM products WHERE product_id = 1;
```

The first SELECT shows stock 0; the second shows the real
value again. `ROLLBACK` undoes everything since `BEGIN` —
that is the only undo in SQL, and it only works inside a
transaction you started. Compare with step 3: `DROP TABLE`
outside a transaction has no undo at all. (You can wrap a
DROP in a transaction too — `BEGIN; DROP TABLE reviews;
ROLLBACK;` leaves the table intact. Try it. Then never drop
a table outside a transaction again.)

The real pattern, for a change that must be all-or-nothing —
a refund, say:

```sql
BEGIN;
UPDATE orders SET status = 'refunded' WHERE order_id = 42;
-- (and the matching inventory / ledger update would go here)
COMMIT;
```

Either both statements land, or neither does. If the second
one fails, `ROLLBACK` instead of `COMMIT` and the order is
still paid. Lab 04's fix ran inside one transaction for
exactly this reason.

## Expected output

- `backup.sh` — a `.dump` file, about 3 MB, in `backups/`.
- After the DROP — `relation "reviews" does not exist`.
- After the restore — `reviews` is back, count matches step
  2 (404, or 402 after Lab 04).
- `shop_read` DELETE — `permission denied for table reviews`.
- `shop_write` DROP — `must be owner of table reviews`.
- The ROLLBACK demo — stock unchanged after the rollback.

## Check your work

- [ ] `backups/` contains a `.dump` file from today.
- [ ] `pg_restore -l` on it lists the five tables.
- [ ] You wrote down the review and order counts before the
      DROP.
- [ ] After the restore, both counts match what you wrote
      down.
- [ ] `shop_read` can SELECT and cannot DELETE.
- [ ] `shop_write` can UPDATE and cannot DROP.
- [ ] The ROLLBACK demo leaves the stock unchanged.
- [ ] `bash tools/check-db.sh` is green again (13 passed)
      — or fails only on the counts Lab 04 changed, which
      you can explain.

## Gotchas

- **`pg_dump: command not found`** — pg_dump ships with the
  Postgres client package, but some minimal installs omit
  it. Install `postgresql-client` (Linux) or the full
  PostgreSQL package (macOS `brew install postgresql`).
- **Restoring over the live database does not work.**
  `pg_restore` into a database that already has the tables
  fails with "already exists" errors. That is why
  `restore.sh` drops and recreates the database first.
- **The dump does not contain roles.** After a full-server
  loss you recreate them from `roles.sql`. Keep that file
  with the backup.
- **`DROP TABLE` outside a transaction cannot be undone.**
  Inside `BEGIN; ... ROLLBACK;` it can. Make the transaction
  a habit for every destructive statement.
- **Backups belong somewhere else.** A backup on the same
  disk as the database dies with the disk. This lab keeps
  them in `backups/` for convenience; a real shop copies
  them off the machine. The habit matters more than the
  destination.
