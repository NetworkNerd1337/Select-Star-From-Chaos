-- break-it.sql — Capstone: break the database four ways.
--
-- Run it ONLY after step 1 of the capstone README (reset to
-- the seed, then take a backup with backup.sh). It breaks
-- the database on purpose; the capstone is fixing it.
--
-- The four faults:
--   1. A third Maya Chen (another duplicate customer) and a
--      new orphan order (customer 999999).
--   2. Two order totals wrong by exactly 500 (orders 10, 20).
--   3. The reviews table is dropped outright.
--   4. The dashboard query is slow again — no data change,
--      just the missing index and the to_char() predicate.
--      (Fault 4 needs no SQL here; the README gives you the
--      slow query and you diagnose it with EXPLAIN ANALYZE.)
--
-- After this file, the database is: 61 customers, 100,003
-- orders, 3 orphan orders, 5 wrong totals (3 from the seed
-- plus 2 new ones), no reviews table at all. verify.sh checks
-- all of it after you fix it.

-- Fault 1a: a third Maya Chen with the same email.
INSERT INTO customers (first_name, last_name, email, phone, city, state)
VALUES ('Maya', 'Chen', 'maya.chen@example.com', '5550149999', 'Portland', 'OR');

-- Fault 1b: an order for a customer who does not exist.
-- (No items: this order has a total but nothing behind it,
-- which your recompute in the fix must handle.)
INSERT INTO orders (customer_id, order_date, status, total)
VALUES (999999, now(), 'paid', 42.00);

-- Fault 2: two totals wrong by exactly 500.
UPDATE orders SET total = total + 500 WHERE order_id IN (10, 20);

-- Fault 3: the reviews table is gone.
DROP TABLE reviews;
