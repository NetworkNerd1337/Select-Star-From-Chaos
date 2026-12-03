-- audit.sql — Lab 04: measure the mess before you touch it.
--
-- Run it:  psql -f labs/04-data-quality-chaos/audit.sql
-- Every number here is a claim about the seed data. Write the
-- numbers down — verify.sql at the end of the lab re-runs the
-- same checks and every one of them must be zero (except the
-- one that is supposed to stay).
--
-- Expected results (captured from a real run of the seed):
--   duplicate_email_pairs  2
--   orphan_orders          2
--   wrong_totals           3
--   bad_ratings            2
--   null_price_products    1
--   negative_stock         1
--   null_emails            1  (legitimate — kept, not fixed)
--   guest_reviews          1  (legitimate — kept, not fixed)

-- 1. Same email, more than one customer (case-insensitive).
SELECT lower(email) AS email, count(*) AS customers,
       string_agg(customer_id::text, ', ' ORDER BY customer_id) AS ids
FROM customers
WHERE email IS NOT NULL
GROUP BY lower(email)
HAVING count(*) > 1;

-- 2. Orders pointing at customers who do not exist.
SELECT count(*) AS orphan_orders
FROM orders o
LEFT JOIN customers c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL;

-- 3. Stored totals that do not match the items.
SELECT count(*) AS wrong_totals
FROM orders o
LEFT JOIN (
    SELECT order_id, sum(quantity * unit_price) AS items_total
    FROM order_items GROUP BY order_id
) i ON i.order_id = o.order_id
WHERE o.total <> COALESCE(i.items_total, 0);

-- 4. Ratings outside 1-5.
SELECT review_id, product_id, customer_id, rating
FROM reviews
WHERE rating IS NOT NULL AND (rating < 1 OR rating > 5);

-- 5. Products with no price, and products with negative stock.
SELECT product_id, title, price, stock
FROM products
WHERE price IS NULL OR stock < 0;

-- 6. Customers with no email (legitimate — one signup never
-- gave one). This one is measured, not fixed.
SELECT customer_id, first_name, last_name
FROM customers
WHERE email IS NULL;

-- 7. Phones in how many formats? (Three, if you look.)
SELECT phone FROM customers WHERE phone IS NOT NULL LIMIT 5;
SELECT count(DISTINCT regexp_replace(phone, '\D', '', 'g')) AS distinct_digit_shapes
FROM customers WHERE phone IS NOT NULL;
