# Capstone — The Database Is on Fire

Four faults, one incident, everything you learned — under
pressure, with a report at the end.

> **Purpose:** the labs so far taught one skill at a time.
> Real incidents do not do that. This one combines all of
> them: dirty data, wrong totals, a dropped table, and a slow
> query, all at once, and the only way out is the same loop
> every lab taught — measure, decide, fix inside a
> transaction, prove it.

| Time | Level | You need first |
| --- | --- | --- |
| About 90 minutes | Intermediate | Labs 00–06, all of them |

## The incident

Monday morning. The order-detail page is timing out, the
monthly revenue report does not add up, and a customer
called to say their order history shows someone else's
orders. You open the database and find four faults:

1. **A third Maya Chen** — another duplicate customer — and
   a new orphan order for a customer who does not exist.
2. **Two order totals wrong** by exactly 500, on top of the
   three the seed already had wrong.
3. **The reviews table is gone.** Dropped. Somebody ran the
   wrong command in the wrong terminal.
4. **The dashboard query is slow again** — the monthly
   revenue report that Lab 05 fixed is timing out.

Your job: fix all four, prove all four, and write the
incident report. The database must end up better than it
started — not just repaired, but protected.

## Steps

### 0. Start from a known state

```bash
bash tools/reset-db.sh
```

The capstone is a fresh incident on a fresh copy of the
mess. Resetting gives you the seeded database (60 customers,
100,002 orders, the usual duplicates and orphans) so the
fault counts in this README are exact. Do not skip this —
diagnosing an incident you cannot reproduce is guessing.

### 1. Take a backup first

```bash
bash labs/06-backups-users-and-safety/backup.sh
```

You are about to need this backup in step 4. If you skip
this step, fault 3 is unfixable — there is no other copy of
the reviews table. That is not a trick; it is the lesson.
Write down the backup filename.

### 2. Break it

```bash
psql -f labs/capstone/break-it.sql
```

Read the file first — it says exactly what it breaks. After
it runs: 61 customers, 100,003 orders, 3 orphan orders, 6
mismatched totals (the seed's 3, plus 2 new ones, plus the
orphan with a total and no items), and no reviews table at
all. The dashboard query from Lab 05 is slow again, because
the index was never kept.

### 3. Diagnose before you fix anything

Run the Lab 04 audit:

```bash
psql -f labs/04-data-quality-chaos/audit.sql
```

It will error partway through — the bad-ratings query
references `reviews`, which no longer exists. That error IS
a finding: it is how you confirm fault 3. The checks that
do run will show the duplicates (now 3 Mayas), the orphans
(now 3), and the wrong totals (now 6).

Then measure the slow query:

```bash
psql -f labs/05-indexes-and-performance/slow-query.sql
```

Query 1 is back to sequential scans and ~200 ms. The
diagnosis is the same as Lab 05: a function on the date
column, and no index to use even if the predicate were
rewritten.

Write down what you found, in the incident report template,
before you change anything. The report is written during the
incident, not after it.

### 4. Fix it — in this order

The order matters: the restore comes first, because the
duplicate merge re-points reviews, and there are no reviews
to re-point until the table is back.

**Fault 3 first — restore the reviews table.** Use the
backup from step 1. You do not need to restore the whole
database (the rest of it is fine) — restore just the one
table:

```bash
pg_restore -d chaosdb --table=reviews backups/chaosdb-*.dump
```

(Use the actual filename from step 1.) Then check:
`SELECT count(*) FROM reviews;` — 404. The restore brings
the table back WITH its two bad ratings (0 and 6) — the
backup was taken from the seed, mess included. Delete them,
Lab 04 style:

```sql
DELETE FROM reviews
WHERE rating IS NOT NULL AND (rating < 1 OR rating > 5);
```

**Fault 1 — merge the duplicates, re-point the orphans.**
Lab 04's technique, applied to the new mess — but Lab 04's
`fix.sql` hardcodes the two seed pairs. The capstone has a
third Maya, so merge by rule instead of by id: keep the
lowest `customer_id` in each duplicate email group,
re-point everything else to it, then delete the extras.

```sql
WITH dup AS (
    SELECT lower(email) AS e, min(customer_id) AS keep_id
    FROM customers WHERE email IS NOT NULL
    GROUP BY lower(email) HAVING count(*) > 1
),
extra AS (
    SELECT c.customer_id, d.keep_id
    FROM customers c JOIN dup d ON lower(c.email) = d.e
    WHERE c.customer_id <> d.keep_id
)
UPDATE orders SET customer_id = extra.keep_id
FROM extra WHERE orders.customer_id = extra.customer_id;
```

Run the same `UPDATE` against `reviews` (with the `dup`
and `extra` CTEs repeated — a CTE lives for one statement
only), then delete the extras:

```sql
DELETE FROM customers
WHERE customer_id IN (
    SELECT c.customer_id
    FROM customers c
    JOIN (SELECT lower(email) AS e, min(customer_id) AS keep_id
          FROM customers WHERE email IS NOT NULL
          GROUP BY lower(email) HAVING count(*) > 1) d
      ON lower(c.email) = d.e
    WHERE c.customer_id <> d.keep_id
);
```

Then re-point the three orphan orders to a placeholder
"Unknown Customer" (create it first, as in Lab 04). Do it
all inside one transaction.

**Fault 2 — recompute the totals.** Lab 04's recompute fixes
the five orders that have items. The sixth mismatch is the
orphan from `break-it.sql`: it has a total of $42.00 and no
items at all, so the recompute does not touch it. Handle it
directly:

```sql
UPDATE orders SET total = 0
WHERE order_id NOT IN (SELECT order_id FROM order_items)
  AND total <> 0;
```

An order with no items has a total of zero. That is the only
honest value for it.

**Fault 4 — the slow query, fixed properly this time.** The
Lab 05 fix, applied and this time KEPT:

```sql
CREATE INDEX idx_items_order ON order_items (order_id);
CREATE INDEX idx_orders_date ON orders (order_date);
```

And the dashboard query is rewritten to a date range (Lab
05, query 2). This time the indexes stay: the order-detail
lookup is a hot path — the incident report is where you
justify keeping them, with the pgbench numbers from Lab 05
(38 TPS without, 4,100 with).

### 5. Prove it

```bash
bash labs/capstone/verify.sh
```

Expect all 10 checks PASS:

- 0 duplicate email groups, 0 orphan orders, 0 wrong totals
- reviews back: 402 rows (404 restored, then the 2 bad
  ratings deleted), 0 bad ratings
- 59 customers, 100,003 orders
- the `idx_items_order` index exists, and the single-order
  lookup uses it
- the placeholder customer exists

If any check fails, read what it says and fix that one
thing. Do not edit `verify.sh` to make it pass — the checks
are the incident's definition of done.

### 6. Write the incident report

Fill in `incident-report-template.md` — what happened,
impact, timeline, root cause, what fixed it, what stops it
happening again, and what you would do differently. The
report is part of the capstone, not an afterthought: in a
real job, the report is what the next person reads when it
happens again.

## Expected output

- After `break-it.sql`: 61 customers, 100,003 orders, 3
  orphans, 6 wrong totals, no reviews table.
- After the fix: `verify.sh` — 10 passed, 0 failed.
- The incident report — filled in, in your own words.

## Check your work

- [ ] You reset to the seed before breaking anything.
- [ ] You took a backup BEFORE running `break-it.sql`.
- [ ] You diagnosed before fixing, and wrote the findings
      down.
- [ ] The restore brought back 404 reviews (then you
      deleted the 2 bad ratings).
- [ ] The duplicate merge and orphan re-pointing are in one
      transaction.
- [ ] The item-less orphan's total is 0, not 42.
- [ ] Both indexes exist when you finish — this time they
      stay.
- [ ] `verify.sh` — 10 passed, 0 failed.
- [ ] The incident report is filled in.

## Gotchas

- **No backup, no fix for fault 3.** If you skipped step 1,
  the reviews are gone for good and the only way back is
  `tools/reset-db.sh` — which is itself a lesson about
  backups, just a more expensive one.
- **Restore the table, not the database.** Restoring the
  whole database would wipe the other faults' evidence and
  the fixes you already made. `pg_restore --table=reviews`
  is the precise tool.
- **The merge must come after the restore.** The duplicate
  merge re-points reviews; with no reviews table, that step
  fails. Order is part of the fix.
- **The item-less orphan needs its own statement.** The
  recompute only touches orders that have items. An order
  with a total and no items is a different fault with a
  different fix.
- **Keep the indexes this time — and say why.** "The
  incident report justifies keeping them" is the point: an
  index you keep without a reason is technical debt; an
  index you keep with a measured reason is engineering.
