-- verify.sql — Lab 04: prove the cleanup worked.
--
-- Run it:  psql -f labs/04-data-quality-chaos/verify.sql
-- Run audit.sql first, then fix.sql, then this file. Every
-- check must say PASS. If any says FAIL, the cleanup is
-- incomplete — restore with bash tools/reset-db.sh and
-- re-run fix.sql.

SELECT 'duplicate_email_pairs' AS check_name,
       count(*) AS actual, 0 AS expected,
       CASE WHEN count(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS result
FROM (
    SELECT lower(email) FROM customers
    WHERE email IS NOT NULL GROUP BY lower(email) HAVING count(*) > 1
) d
UNION ALL
SELECT 'orphan_orders',
       count(*), 0,
       CASE WHEN count(*) = 0 THEN 'PASS' ELSE 'FAIL' END
FROM orders o
LEFT JOIN customers c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL
UNION ALL
SELECT 'wrong_totals',
       count(*), 0,
       CASE WHEN count(*) = 0 THEN 'PASS' ELSE 'FAIL' END
FROM orders o
LEFT JOIN (
    SELECT order_id, sum(quantity * unit_price) AS items_total
    FROM order_items GROUP BY order_id
) i ON i.order_id = o.order_id
WHERE o.total <> COALESCE(i.items_total, 0)
UNION ALL
SELECT 'bad_ratings',
       count(*), 0,
       CASE WHEN count(*) = 0 THEN 'PASS' ELSE 'FAIL' END
FROM reviews
WHERE rating IS NOT NULL AND (rating < 1 OR rating > 5)
UNION ALL
SELECT 'null_price_products',
       count(*), 0,
       CASE WHEN count(*) = 0 THEN 'PASS' ELSE 'FAIL' END
FROM products WHERE price IS NULL
UNION ALL
SELECT 'negative_stock',
       count(*), 0,
       CASE WHEN count(*) = 0 THEN 'PASS' ELSE 'FAIL' END
FROM products WHERE stock < 0
UNION ALL
SELECT 'customers_total',
       count(*), 59,
       CASE WHEN count(*) = 59 THEN 'PASS' ELSE 'FAIL' END
FROM customers
UNION ALL
SELECT 'orders_total',
       count(*), 100002,
       CASE WHEN count(*) = 100002 THEN 'PASS' ELSE 'FAIL' END
FROM orders;
