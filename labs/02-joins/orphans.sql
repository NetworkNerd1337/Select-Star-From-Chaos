-- orphans.sql — Lab 02: the orphaned orders in full.
--
-- Run it:  psql -f labs/02-joins/orphans.sql
-- Shows the two orphaned orders, their items, and what the
-- orders table would look like if the foreign key had existed.

-- The orphans themselves.
SELECT o.order_id, o.customer_id, o.order_date, o.status, o.total
FROM orders o
LEFT JOIN customers c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL
ORDER BY o.order_id;

-- What they bought (the items are real — only the customer
-- link is missing).
SELECT oi.order_id, p.title, oi.quantity, oi.unit_price
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
WHERE oi.order_id IN (100001, 100002)
ORDER BY oi.order_id, oi.order_item_id;

-- What the database would have said if orders.customer_id
-- had a foreign key: this INSERT fails on a database with
-- the constraint, and succeeds on this one.
-- (It is commented out so the file can run cleanly. Paste it
-- into psql to see the difference between this database and
-- a constrained one — Lab 04 adds the constraint for real.)
-- INSERT INTO orders (customer_id, order_date, status, total)
-- VALUES (999903, now(), 'paid', 0);
