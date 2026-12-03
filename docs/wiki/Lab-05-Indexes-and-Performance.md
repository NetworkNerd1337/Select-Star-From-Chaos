# Lab 05 — Indexes and Performance

EXPLAIN ANALYZE, one query that takes seconds, and the
right index that takes it to milliseconds. About 90 minutes.
The difference is measured with pgbench, not asserted.

## The slow query

The dashboard's monthly-revenue query, written the way a
beginner writes it — with `to_char(order_date, 'YYYY-MM')`
in the WHERE clause. It takes about 200 ms and scans every
row, because a function on the column means the index (if
there were one) cannot be used.

## The fix, in two parts

1. **Rewrite the predicate.** A date range instead of a
   function: `order_date >= DATE '2026-09-01' AND
   order_date < DATE '2026-10-01'`. Same question, ~100 ms
   without an index — and now the planner *can* use one.
2. **Add the index.** `CREATE INDEX idx_orders_date ON
   orders (order_date)` takes it to ~49 ms (Bitmap Index
   Scan, ~4x). For the order-detail lookup, `CREATE INDEX
   idx_items_order ON order_items (order_id)` is the
   dramatic one: 56.6 ms (Parallel Seq Scan) → 0.144 ms
   (Index Scan), ~390x.

## The measurement

`measure.sh` runs pgbench, 4 clients for 15 seconds,
before and after the index:

| | Without the index | With the index |
| --- | --- | --- |
| Throughput | 38.5 TPS | 4,133 TPS |
| Latency | 104 ms | 0.97 ms |
| Index size | — | 3.9 MB |

About 107x. That is the number that makes the lab: not a
theory about indexes, a measurement.

## What you learn

- **Read EXPLAIN before you fix anything.** The plan says
  Seq Scan or Index Scan, and the timing is right there.
  Guessing which index to add is slower than reading.
- **A function on a column defeats the index.** The rewrite
  matters as much as the index — an index on `order_date`
  cannot serve `to_char(order_date, ...)`.
- **An index can make a query slower.** An index on
  `orders(order_date)` alone can push the planner into a
  nested loop into `order_items(order_id)`, which has no
  index — foreign keys do not create indexes. The lab
  documents a runaway query that had to be killed. Always
  use a statement timeout when experimenting.
- **Indexes cost.** 3.9 MB of disk, and every INSERT pays
  for the index. The lab drops the indexes at the end on
  purpose: keeping one is a decision, and the capstone is
  where you make it.

## Check your work

- [ ] The `to_char` query runs in ~200 ms; the rewritten
      query in ~100 ms without an index.
- [ ] The single-order lookup uses an Index Scan at ~0.14 ms.
- [ ] pgbench shows roughly 100x between the two runs.
- [ ] The indexes are dropped at the end — the database is
      back to its seeded state.

The full lab README, with the plans and the pgbench output,
is in the repository at
[`labs/05-indexes-and-performance/README.md`](https://github.com/NetworkNerd1337/Select-Star-From-Chaos/blob/main/labs/05-indexes-and-performance/README.md).

**Next:** [Lab 06 — Backups, Users, and Safety](Lab-06-Backups-Users-and-Safety)
