-- fix.sql — Lab 04: clean up the mess.
--
-- Run it:  psql -f labs/04-data-quality-chaos/fix.sql
-- Everything runs inside ONE transaction: if any statement
-- fails, nothing is saved. Read the whole file before you run
-- it — every step has a comment saying what it does and why.
--
-- Run audit.sql FIRST and write the numbers down. Run
-- verify.sql after this file. If verify.sql fails, the
-- transaction already committed, so restore with
-- bash tools/reset-db.sh and try again.
--
-- The decisions baked into this fix (each one is discussed
-- in the lab README — none of them is the only possible
-- answer):
--   * Duplicates merge into the lowest customer_id; orders and
--     reviews are re-pointed first, then the extra row is
--     deleted. Nothing is lost except a duplicate row.
--   * Orphan orders are NOT deleted. They are real revenue, so
--     they are re-pointed to a placeholder "Unknown Customer"
--     and kept. Deleting revenue history is almost always the
--     wrong call.
--   * The three wrong totals are recomputed from the items.
--   * The unpriced product gets the median price of its
--     category (Cookbooks: $28.95), because a price had to
--     come from somewhere and the category median is the least
--     arbitrary choice.
--   * Negative stock becomes 0.
--   * The two out-of-range ratings are deleted — they are not
--     real reviews, they are input errors.
--   * Phone numbers are normalized to digits only.
--   * Then constraints are added so none of it can come back:
--     a foreign key on orders.customer_id, CHECKs on rating
--     and stock, NOT NULL on price, and a unique index on
--     lower(email).

BEGIN;

-- Step 1. Re-point orders and reviews from duplicate
-- customers to the surviving (lowest) customer_id.
-- Affects 3,248 orders and 18 reviews.
WITH dupes AS (
    SELECT min(customer_id) AS keep_id, lower(email) AS email
    FROM customers
    WHERE email IS NOT NULL
    GROUP BY lower(email)
    HAVING count(*) > 1
),
extra AS (
    SELECT c.customer_id AS drop_id, d.keep_id
    FROM customers c
    JOIN dupes d ON lower(c.email) = d.email
    WHERE c.customer_id <> d.keep_id
)
UPDATE orders o
SET customer_id = e.keep_id
FROM extra e
WHERE o.customer_id = e.drop_id;

WITH dupes AS (
    SELECT min(customer_id) AS keep_id, lower(email) AS email
    FROM customers
    WHERE email IS NOT NULL
    GROUP BY lower(email)
    HAVING count(*) > 1
),
extra AS (
    SELECT c.customer_id AS drop_id, d.keep_id
    FROM customers c
    JOIN dupes d ON lower(c.email) = d.email
    WHERE c.customer_id <> d.keep_id
)
UPDATE reviews r
SET customer_id = e.keep_id
FROM extra e
WHERE r.customer_id = e.drop_id;

-- Step 2. Delete the duplicate customer rows (2 rows).
-- This only works because step 1 re-pointed everything
-- first: reviews.customer_id has a foreign key, and the
-- delete would fail while any review still pointed at a
-- duplicate.
WITH dupes AS (
    SELECT min(customer_id) AS keep_id, lower(email) AS email
    FROM customers
    WHERE email IS NOT NULL
    GROUP BY lower(email)
    HAVING count(*) > 1
)
DELETE FROM customers c
USING dupes d
WHERE lower(c.email) = d.email
  AND c.customer_id <> d.keep_id;

-- Step 3. Create the placeholder customer for the orphans,
-- then re-point the orphan orders to it (2 rows).
INSERT INTO customers (first_name, last_name, email, phone, city, state)
VALUES ('Unknown', 'Customer', NULL, NULL, NULL, NULL);

UPDATE orders
SET customer_id = (SELECT max(customer_id) FROM customers)
WHERE customer_id NOT IN (SELECT customer_id FROM customers);

-- Step 4. Recompute the three wrong totals from the items.
UPDATE orders o
SET total = i.items_total
FROM (
    SELECT order_id, sum(quantity * unit_price) AS items_total
    FROM order_items GROUP BY order_id
) i
WHERE o.order_id = i.order_id
  AND o.total <> i.items_total;

-- Step 5. Price the unpriced product at its category median.
UPDATE products
SET price = (
    SELECT percentile_cont(0.5) WITHIN GROUP (ORDER BY price)
    FROM products WHERE category = 'Cookbooks' AND price IS NOT NULL
)
WHERE price IS NULL;

-- Step 6. Negative stock becomes 0.
UPDATE products SET stock = 0 WHERE stock < 0;

-- Step 7. Delete the two out-of-range ratings.
DELETE FROM reviews
WHERE rating IS NOT NULL AND (rating < 1 OR rating > 5);

-- Step 8. Normalize phone numbers to digits only.
UPDATE customers
SET phone = regexp_replace(phone, '\D', '', 'g')
WHERE phone IS NOT NULL;

-- Step 9. Add the constraints so it cannot come back.
ALTER TABLE orders
    ADD CONSTRAINT orders_customer_id_fk
    FOREIGN KEY (customer_id) REFERENCES customers (customer_id);

ALTER TABLE reviews
    ADD CONSTRAINT reviews_rating_check
    CHECK (rating IS NULL OR (rating BETWEEN 1 AND 5));

ALTER TABLE products
    ADD CONSTRAINT products_stock_check CHECK (stock >= 0);

ALTER TABLE products
    ALTER COLUMN price SET NOT NULL;

CREATE UNIQUE INDEX customers_email_lower_uidx
    ON customers (lower(email));

COMMIT;

-- What changed (verify with verify.sql):
--   customers: 60 -> 59 (2 duplicates out, 1 placeholder in)
--   orphan orders: 2 -> 0
--   wrong totals: 3 -> 0
--   bad ratings: 2 -> 0
--   unpriced products: 1 -> 0
--   negative stock: 1 -> 0
--   NULL emails: still 1 (Priya Nair — legitimate, kept)
--   guest reviews: still 1 (legitimate, kept)
