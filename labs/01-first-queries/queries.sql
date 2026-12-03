-- queries.sql — Lab 01: first queries.
--
-- Run it:  psql -f labs/01-first-queries/queries.sql
-- Or paste one query at a time into psql and read the result
-- before moving on. The second way teaches more.
--
-- Every query here reads from the seeded Fern & Fable data.
-- Expected row counts are in the comments; they were captured
-- from a real run of the seed (see VERIFICATION.md).

-- 1. How many customers do we have?
SELECT count(*) AS customers FROM customers;

-- 2. How many products, and how many categories?
SELECT count(*) AS products FROM products;
SELECT DISTINCT category FROM products ORDER BY category;

-- 3. The five most expensive products.
SELECT title, author, price
FROM products
ORDER BY price DESC
LIMIT 5;

-- 4. Every mystery novel, cheapest first.
SELECT title, author, price
FROM products
WHERE category = 'Mystery'
ORDER BY price ASC;

-- 5. Customers in Oregon, by last name.
SELECT first_name, last_name, email, city
FROM customers
WHERE state = 'OR'
ORDER BY last_name;

-- 6. Customers who never gave an email address.
SELECT first_name, last_name, city
FROM customers
WHERE email IS NULL;

-- 7. Orders from the last 30 days of data.
-- (The data ends 2026-11-30, so "last 30 days" is measured
-- from the newest order, not from today — now() would find
-- nothing, because the data is historical.)
SELECT count(*) AS recent_orders
FROM orders
WHERE order_date >= (SELECT max(order_date) FROM orders) - INTERVAL '30 days';

-- 8. Paid orders only — and how many are NOT paid.
SELECT count(*) AS paid_orders
FROM orders
WHERE status = 'paid';

SELECT status, count(*) AS orders
FROM orders
GROUP BY status
ORDER BY orders DESC;

-- 9. Books with "river" in the title (case-insensitive).
SELECT title, author, price
FROM products
WHERE title ILIKE '%river%';

-- 10. The three cheapest cookbooks.
SELECT title, price
FROM products
WHERE category = 'Cookbooks'
ORDER BY price ASC
LIMIT 3;
