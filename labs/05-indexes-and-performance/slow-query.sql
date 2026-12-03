-- slow-query.sql — Lab 05: one slow query, three ways.
--
-- Run it:  psql -f labs/05-indexes-and-performance/slow-query.sql
-- Read the EXPLAIN ANALYZE output for each query. The numbers
-- below were measured on the builder's machine (Postgres 16,
-- small VM); yours will differ in absolute terms, but the
-- shape — what the planner does — will be the same.
--
-- Query 1 is the slow one: a dashboard query for March 2026
-- revenue by product. It takes ~200 ms and reads every row of
-- both big tables, because to_char() on the column stops the
-- planner using any index on order_date.
--
-- Query 2 is the same question rewritten with a date range.
-- Without an index it is no faster (~100 ms). WITH an index
-- on orders(order_date) it drops to ~50 ms, and EXPLAIN shows
-- a Bitmap Index Scan instead of a Seq Scan.
--
-- Query 3 is a single-order lookup: 56 ms without an index
-- on order_items(order_id), 0.14 ms with one — about 400x
-- faster. That is the query benchmark.pgbench hammers under
-- load in measure.sh.

-- 1. The slow dashboard query (function on the column).
EXPLAIN ANALYZE
SELECT p.title, sum(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
JOIN orders o ON o.order_id = oi.order_id
WHERE to_char(o.order_date, 'YYYY-MM') = '2026-03'
GROUP BY p.title
ORDER BY revenue DESC
LIMIT 10;

-- 2. The same question, rewritten as a range.
--    Run this before AND after creating the index:
--      CREATE INDEX idx_orders_date ON orders (order_date);
--    Watch the plan change from Seq Scan to Bitmap Index Scan.
EXPLAIN ANALYZE
SELECT p.title, sum(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
JOIN orders o ON o.order_id = oi.order_id
WHERE o.order_date >= DATE '2026-03-01'
  AND o.order_date <  DATE '2026-04-01'
GROUP BY p.title
ORDER BY revenue DESC
LIMIT 10;

-- 3. A single-order lookup.
--    Run this before AND after creating the index:
--      CREATE INDEX idx_items_order ON order_items (order_id);
--    Without it: Parallel Seq Scan, ~56 ms. With it: Index
--    Scan, ~0.14 ms.
EXPLAIN ANALYZE
SELECT order_id, product_id, quantity, unit_price
FROM order_items
WHERE order_id = 42424;
