# Lab 05 — Indexes and Performance

The database is fast until it is not. Find out why, with
numbers.

> **Purpose:** "add an index" is the most given and least
> understood advice in databases. This lab makes it concrete:
> read EXPLAIN ANALYZE, see the sequential scan, add the
> index, and measure the difference under load — then learn
> the two ways an index does not help at all.

| Time | Level | You need first |
| --- | --- | --- |
| About 60 minutes | Intermediate | Lab 03 — aggregates; a rough idea of what an index is |

## What you are measuring

Three queries, all real, all against the seeded 100,002
orders and 250,005 order items:

1. **The dashboard query** — March 2026 revenue by product.
   Slow because it filters with a function on the date
   column.
2. **The same question as a range** — the rewrite that lets
   an index help.
3. **A single-order lookup** — the query an order-detail page
   runs a thousand times a day.

The numbers in this README were measured on the builder's
machine (Postgres 16, a small VM). Yours will differ in
absolute terms — a faster laptop gives smaller numbers — but
the ratios and the plans will look the same. The ratio is the
lesson, not the millisecond.

## Steps

### 1. Read the slow query's plan

```bash
psql -f labs/05-indexes-and-performance/slow-query.sql
```

Query 1 — the dashboard query with
`to_char(o.order_date, 'YYYY-MM') = '2026-03'` — takes about
200 ms. Read its plan:

- `Parallel Seq Scan on order_items` — Postgres reads all
  250,005 items, because nothing tells it which ones belong
  to March.
- `Parallel Seq Scan on orders` — and all 100,002 orders, for
  the same reason.
- `Hash Join` and a sort on top.

A sequential scan is not a bug. It is the right plan when
the query genuinely needs most of the table. It is the wrong
plan when the query needs 4,459 rows out of 100,002 — which
is what March is. The planner cannot know March is small
until something lets it find March's rows directly. That
something is an index.

### 2. The rewrite matters as much as the index

Query 1 filters with `to_char(o.order_date, 'YYYY-MM') =
'2026-03'` — a function applied to the column. **A b-tree
index on `order_date` cannot answer a question asked about
`to_char(order_date)`.** The function has to be computed for
every row before the comparison can happen, so the planner
scans. This is the most common performance mistake in SQL:
wrapping an indexed column in a function.

Query 2 asks the same question as a range:

```sql
WHERE o.order_date >= DATE '2026-03-01'
  AND o.order_date <  DATE '2026-04-01'
```

No function on the column. Without an index it is no faster
(about 100 ms — still two sequential scans). The rewrite
alone changes nothing; it only makes the index *usable*.
Both halves are needed: a usable predicate and an index on
the column it predicates.

### 3. Add the index and watch the plan change

```sql
CREATE INDEX idx_orders_date ON orders (order_date);
```

Re-run query 2. It now takes about 50 ms, and the plan
shows a `Bitmap Index Scan on idx_orders_date` instead of a
sequential scan on orders. Four times faster — a real
improvement, but not a dramatic one, because the query still
reads all 250,005 order items: the join side has no index
either. Keep the index for now; step 5 drops both.

```sql
DROP INDEX idx_orders_date;
```

### 4. The single-order lookup — where indexes earn their keep

Query 3:

```sql
SELECT order_id, product_id, quantity, unit_price
FROM order_items
WHERE order_id = 42424;
```

Without an index: a parallel sequential scan of 250,005
rows to find 1 row — about 57 ms. With the index:

```sql
CREATE INDEX idx_items_order ON order_items (order_id);
```

the same query takes about 0.14 ms — an `Index Scan`, about
400 times faster. This is the query shape indexes exist for:
one row (or a few) out of a large table, looked up by an
exact value. Keep this index for step 5, then drop it:

```sql
DROP INDEX idx_items_order;
```

### 5. Measure under load — the number that matters

A single query in isolation flatters everyone. Run the load
test, which hammers the single-order lookup with four
concurrent clients for 15 seconds:

```bash
bash labs/05-indexes-and-performance/measure.sh
```

Measured on the builder's machine:

| | Throughput | Average latency |
| --- | --- | --- |
| Without the index | 38 transactions/sec | 104 ms |
| With the index | 4,133 transactions/sec | 0.97 ms |

About 107 times the throughput, latency from 104 ms to
under 1 ms. The index itself is 3.9 MB. That is the whole
trade: a few megabytes of disk and a small cost on every
write, for a hundredfold faster read. Whether the trade is
worth it depends on the read/write ratio — which is why
"just add an index" is advice, not a law.

The script drops the index when it finishes, so the
database is back to its seeded state. If you want to keep an
index, create it again by hand — deliberately, not by
accident.

### 6. When an index does not help

Two cases, both worth knowing:

- **The query needs most of the table.** A monthly report
  over all of 2026 reads nearly everything; the planner will
  (correctly) sequential-scan, index or not. Do not add an
  index and then wonder why the plan did not change.
- **The write side pays.** Every INSERT into `order_items`
  now also writes to each of its indexes. On a write-heavy
  table with five indexes, the indexes can cost more than
  they save. `pg_stat_user_indexes` shows which indexes are
  actually used — an index with zero scans is dead weight.

## Expected output

- Dashboard query (query 1): about 200 ms, sequential scans
  on both big tables.
- Range query (query 2): about 100 ms without the index,
  about 50 ms with `idx_orders_date` (Bitmap Index Scan).
- Single lookup (query 3): about 57 ms without the index,
  about 0.14 ms with `idx_items_order` (Index Scan).
- pgbench: about 38 TPS / 104 ms without the index; about
  4,100 TPS / under 1 ms with it.

## Check your work

- [ ] You can explain, from the plan, why query 1 scans
      both tables.
- [ ] Query 2's plan shows a Bitmap Index Scan after you
      create `idx_orders_date`.
- [ ] Query 3's plan shows an Index Scan after you create
      `idx_items_order`, and its time drops below 1 ms.
- [ ] `measure.sh` runs end to end and prints both
      throughputs.
- [ ] After the lab, `\di` in psql shows only the two primary
      key indexes — you dropped the ones you made.
- [ ] You can say when an index would NOT help, with an
      example from this database.

## Gotchas

- **A function on an indexed column defeats the index.**
  `to_char(order_date, ...)` is the example; `lower(email)`,
  `date_trunc(...)`, and arithmetic on the column do the same.
  Rewrite the predicate, then index the column.
- **Foreign keys do not create indexes.** `order_items.order_id`
  references `orders`, but Postgres creates no index on the
  referencing column. Joins and deletes against it scan
  until you add one yourself — which is exactly what this lab
  does.
- **The planner can be right to ignore your index.** If it
  sequential-scans after you create an index, it measured
  both plans and the scan was cheaper. `EXPLAIN ANALYZE` shows
  the actual times — trust them over the theory.
- **pgbench is not in the Postgres client package.** If
  `pgbench --version` fails on your laptop, `measure.sh`
  runs it inside the container instead. The numbers are the
  same either way.
- **Do not keep lab indexes.** The seed is the shared
  starting point for every lab. `measure.sh` drops the index
  it makes; if you created one by hand, drop it before
  moving on.
