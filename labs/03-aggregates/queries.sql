-- queries.sql — Lab 03: aggregates.
--
-- Run it:  psql -f labs/03-aggregates/queries.sql
-- Expected results are in the comments; they were captured
-- from a real run of the seed.

-- 1. How many orders, and what is the average order value?
SELECT count(*) AS orders,
       round(avg(total), 2) AS avg_order_value,
       min(total) AS smallest_order,
       max(total) AS largest_order
FROM orders;

-- 2. Orders by status (the Lab 01 count, done properly).
SELECT status, count(*) AS orders
FROM orders
GROUP BY status
ORDER BY orders DESC;

-- 3. Monthly revenue for the last three months of data.
SELECT to_char(order_date, 'YYYY-MM') AS month,
       count(*) AS orders,
       sum(total) AS revenue
FROM orders
WHERE order_date >= DATE '2026-09-01'
GROUP BY month
ORDER BY month;

-- 4. Revenue by category.
SELECT p.category,
       count(*) AS items_sold,
       sum(oi.quantity * oi.unit_price) AS revenue
FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY revenue DESC;

-- 5. The top 10 products by revenue (Lab 02's query, with
-- the average rating alongside — a second aggregate from a
-- fourth table).
SELECT p.title,
       sum(oi.quantity * oi.unit_price) AS revenue,
       round(avg(r.rating), 2) AS avg_rating,
       count(r.review_id) AS reviews
FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
LEFT JOIN reviews r ON r.product_id = p.product_id
GROUP BY p.product_id, p.title
ORDER BY revenue DESC
LIMIT 10;

-- 6. Categories with more than 30,000 items sold.
SELECT p.category, count(*) AS items_sold
FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.category
HAVING count(*) > 30000
ORDER BY items_sold DESC;

-- 7. Customers with more than 1,700 orders — the heavy
-- buyers. (The answer is a short list, and it is NOT the
-- list from Lab 02's name-grouped query. Compare.)
SELECT c.customer_id, c.first_name, c.last_name,
       count(o.order_id) AS orders,
       sum(o.total) AS lifetime_value
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING count(o.order_id) > 1700
ORDER BY orders DESC;

-- 8. Average rating per product, best first — but only for
-- products with at least 5 reviews.
SELECT p.title,
       round(avg(r.rating), 2) AS avg_rating,
       count(r.review_id) AS reviews
FROM products p
JOIN reviews r ON r.product_id = p.product_id
WHERE r.rating IS NOT NULL
GROUP BY p.product_id, p.title
HAVING count(r.review_id) >= 5
ORDER BY avg_rating DESC, reviews DESC
LIMIT 10;
