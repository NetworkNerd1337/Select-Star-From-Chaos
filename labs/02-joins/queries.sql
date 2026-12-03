-- queries.sql — Lab 02: joins.
--
-- Run it:  psql -f labs/02-joins/queries.sql
-- Or paste one query at a time into psql. The second way
-- teaches more. Expected results are in the comments; they
-- were captured from a real run of the seed.

-- 1. The top 5 customers by number of orders — by name.
-- WARNING: this query has a trap in it. Read the Lab 02
-- README step 5 before you trust the answer.
SELECT c.first_name, c.last_name, count(o.order_id) AS orders
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.first_name, c.last_name
ORDER BY orders DESC
LIMIT 5;

-- 2. The same question, grouped by customer_id instead.
-- This is the correct version. Compare it with query 1.
SELECT c.customer_id, c.first_name, c.last_name, count(o.order_id) AS orders
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY orders DESC
LIMIT 5;

-- 3. Every order with its customer's name and email.
-- (Do NOT run this without LIMIT on the full table — it is
-- 100,000 rows. The LIMIT is the point.)
SELECT o.order_id, o.order_date, o.status, o.total,
       c.first_name, c.last_name, c.email
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
ORDER BY o.order_date DESC
LIMIT 10;

-- 4. Revenue per product: join all three tables.
SELECT p.title, p.author,
       sum(oi.quantity) AS units_sold,
       sum(oi.quantity * oi.unit_price) AS revenue
FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.product_id, p.title, p.author
ORDER BY revenue DESC
LIMIT 10;

-- 5. Products that have NEVER been ordered.
SELECT p.product_id, p.title, p.author
FROM products p
LEFT JOIN order_items oi ON oi.product_id = p.product_id
WHERE oi.order_item_id IS NULL;

-- 6. Customers who have NEVER ordered.
SELECT c.customer_id, c.first_name, c.last_name, c.email
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;

-- 7. The orphaned orders: orders with no customer.
-- There are exactly 2. See orphans.sql for the full detail.
SELECT o.order_id, o.customer_id, o.order_date, o.status, o.total
FROM orders o
LEFT JOIN customers c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL
ORDER BY o.order_id;
