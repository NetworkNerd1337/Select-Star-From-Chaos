-- seed.sql — Fern & Fable Books: the seed data.
--
-- One fictional online bookstore, deliberately messy. The mess is
-- the point: later labs find it, measure it, and clean it up.
--
-- What is baked in on purpose (Lab 04 proves each of these with
-- counts before it fixes them):
--   * Two duplicate-customer pairs: Maya Chen (same person, email
--     in different case) and Tom / Thomas Okafor (same email,
--     different first name).
--   * One customer with a NULL email; one with a NULL phone;
--     phone numbers in three different formats.
--   * Two orphaned orders (customer_id 999901 and 999902) with no
--     matching customer — possible because orders has no FK.
--   * One product never priced (NULL price) and one product with
--     negative stock (-3).
--   * Four bad reviews: a rating of 0, a rating of 6, a NULL
--     rating, and a guest review with a NULL customer_id.
--   * Three orders whose stored total is wrong by exactly 1000.
--   * About 100,000 real orders and 250,000 order items, so Lab 05
--     has enough rows for a slow query to be measurably slow.
--
-- The generated rows use a fixed seed (setseed), so the counts
-- below are stable every time the seed loads. Exact row counts
-- are asserted by tests/test_sql.py and tools/check-db.sh.
--
-- Run from the repo root, after data/schema.sql:
--   psql "$DATABASE_URL" -f data/seed.sql

SELECT setseed(0.42);

-- ------------------------------------------------------------------
-- Customers: 12 hand-written (with the mess), then 48 generated.
-- ------------------------------------------------------------------
INSERT INTO customers (first_name, last_name, email, phone, city, state, created_at) VALUES
    ('Maya',    'Chen',     'maya.chen@example.com',     '(555) 014-2288', 'Portland',  'OR', '2025-01-12 09:14:00+00'),
    ('Maya',    'Chen',     'MAYA.CHEN@EXAMPLE.COM',     '555.014.2288',   'Portland',  'OR', '2025-03-02 11:40:00+00'),
    ('Tom',     'Okafor',   'tom.okafor@example.com',    '5550142299',     'Austin',    'TX', '2025-01-20 15:02:00+00'),
    ('Thomas',  'Okafor',   'tom.okafor@example.com',    '(555) 014-2299', 'Austin',    'TX', '2025-06-18 10:27:00+00'),
    ('Priya',   'Nair',     NULL,                        '555-014-2301',   'Seattle',   'WA', '2025-02-05 08:33:00+00'),
    ('Sam',     'Rivera',   'sam.rivera@example.com',    NULL,             'Denver',    'CO', '2025-02-11 17:48:00+00'),
    ('June',    'Calloway', 'june.calloway@example.com', '(555) 014-2305', 'Chicago',   'IL', '2025-01-08 13:21:00+00'),
    ('Theo',    'Ashford',  'theo.ashford@example.com',  '555.014.2307',   'Boston',    'MA', '2025-04-14 09:55:00+00'),
    ('Ines',    'Duarte',   'ines.duarte@example.com',   '5550142309',     'Miami',     'FL', '2025-05-22 12:10:00+00'),
    ('Marcus',  'Webb',     'marcus.webb@example.com',   '(555) 014-2311', 'Atlanta',   'GA', '2025-03-30 16:44:00+00'),
    ('Astrid',  'Lindqvist','astrid.l@example.com',      '555.014.2313',   'Minneapolis','MN','2025-07-04 10:05:00+00'),
    ('Rosa',    'Delgado',  'rosa.delgado@example.com',  '5550142315',     'Phoenix',   'AZ', '2025-08-19 14:37:00+00');

INSERT INTO customers (first_name, last_name, email, phone, city, state, created_at)
SELECT
    (ARRAY['Ada','Ben','Clara','Diego','Emma','Felix','Greta','Hugo','Ivy','Jonas','Kira','Liam','Mona','Nils','Olga','Pablo','Quinn','Ruth','Stefan','Tara','Umar','Vera','Walt','Xenia','Yusuf','Zoe','Alan','Beth','Carl','Dana','Eli','Fiona','Gus','Hana','Ivan','Jade','Karl','Lena','Milo','Nina','Omar','Paula','Ravi','Sofia','Tomas','Uma','Victor','Wendy','Yara'])[1 + floor(random() * 48)::int],
    (ARRAY['Anderson','Baker','Costa','Diaz','Evans','Fischer','Garcia','Hoffman','Iversen','Johnson','Keller','Lopez','Meyer','Nguyen','Owens','Patel','Quintero','Rossi','Schmidt','Tanaka','Upton','Vargas','Wagner','Xu','Yilmaz','Zhang','Ali','Brooks','Chen','Davis','Ellis','Frost','Gomez','Hughes','Iqbal','Jones','Kim','Larsen','Moore','Novak','Osei','Park','Reed','Singh','Turner','Vogel','Wells','Young'])[1 + floor(random() * 48)::int],
    lower((ARRAY['ada','ben','clara','diego','emma','felix','greta','hugo','ivy','jonas','kira','liam','mona','nils','olga','pablo','quinn','ruth','stefan','tara','umar','vera','walt','xenia','yusuf','zoe'])[1 + floor(random() * 26)::int])
      || '.' ||
    lower((ARRAY['anderson','baker','costa','diaz','evans','fischer','garcia','hoffman','iversen','johnson','keller','lopez','meyer','nguyen','owens','patel','quintero','rossi','schmidt','tanaka','upton','vargas','wagner','xu','yilmaz','zhang'])[1 + floor(random() * 26)::int])
      || (13 + g.n) || '@example.com',
    '(555) 01' || lpad((4000 + g.n)::text, 4, '0'),
    (ARRAY['Portland','Austin','Seattle','Denver','Chicago','Boston','Miami','Atlanta','Phoenix','Dallas'])[1 + floor(random() * 10)::int],
    (ARRAY['OR','TX','WA','CO','IL','MA','FL','GA','AZ','TX'])[1 + floor(random() * 10)::int],
    TIMESTAMP '2025-01-01' + random() * INTERVAL '699 days'
FROM generate_series(1, 48) AS g(n);

-- ------------------------------------------------------------------
-- Products: 40 hand-written books. The last two are the problems:
-- product 39 has negative stock, product 40 was never priced.
-- ------------------------------------------------------------------
INSERT INTO products (title, author, category, price, stock, isbn) VALUES
    ('The Lighthouse at Low Tide',      'June Calloway',   'Fiction',        18.99,  42, '978-1-64329-001-1'),
    ('A Field Guide to Vanishing Birds','Theo Ashford',    'History',        24.95,  18, '978-1-64329-002-8'),
    ('The Cartographer''s Daughter',    'Ines Duarte',     'Fiction',        16.50,  57, '978-1-64329-003-5'),
    ('Salt and Cinder',                 'Marcus Webb',     'Cookbooks',      29.99,  23, '978-1-64329-004-2'),
    ('The Ninth Winter',                'Astrid Lindqvist','Mystery',        14.99,  61, '978-1-64329-005-9'),
    ('Orbit of Small Mercies',          'Priya Raman',     'Science Fiction',19.95,  33, '978-1-64329-006-6'),
    ('The Glassblower''s Apprentice',   'Henri Fabre',     'Fiction',        17.99,  29, '978-1-64329-007-3'),
    ('Notes from a Slow River',         'Daniel Okafor',   'Biography',      22.00,  14, '978-1-64329-008-0'),
    ('The Midnight Pantry',             'Rosa Delgado',    'Cookbooks',      27.50,  26, '978-1-64329-009-7'),
    ('A Grammar of Ghosts',             'Elowen Price',    'Fantasy',        15.99,  48, '978-1-64329-010-3'),
    ('The Clockmaker''s Widow',         'Ingrid Bauer',    'Mystery',        13.99,  52, '978-1-64329-011-0'),
    ('How to Bury a River',             'Samuel Adeyemi',  'Fiction',        16.99,  21, '978-1-64329-012-7'),
    ('The Long Way Down the Mountain',  'Hana Sato',       'Fiction',        18.50,  37, '978-1-64329-013-4'),
    ('Beneath a Copper Sky',            'Felix Wagner',    'Science Fiction',21.95,  19, '978-1-64329-014-1'),
    ('The Beekeeper''s Almanac',        'Greta Hoffman',   'History',        26.00,  12, '978-1-64329-015-8'),
    ('A Study in Smoke',                'Clara Voss',      'Mystery',        14.50,  44, '978-1-64329-016-5'),
    ('The Cartographer of Lost Roads',  'Diego Fuentes',   'Fantasy',        20.99,  31, '978-1-64329-017-2'),
    ('Winter Wheat',                    'Mona Berger',     'Fiction',        15.50,  58, '978-1-64329-018-9'),
    ('The Silent Orchestra',            'Jonas Keller',    'Biography',      23.95,  16, '978-1-64329-019-6'),
    ('Cooking with Fire and Patience',  'Rosa Delgado',    'Cookbooks',      31.00,  20, '978-1-64329-020-2'),
    ('The Paper Garden',                'Ivy Nakamura',    'Fiction',        17.50,  39, '978-1-64329-021-9'),
    ('Signals in the Dark',             'Umar Haddad',     'Science Fiction',19.50,  27, '978-1-64329-022-6'),
    ('The Inheritance of Rain',         'Sofia Marino',    'Fiction',        18.99,  45, '978-1-64329-023-3'),
    ('A Brief History of Bread',        'Walt Berger',     'History',        25.50,  11, '978-1-64329-024-0'),
    ('The Moth Collector',              'Vera Novak',      'Mystery',        13.50,  50, '978-1-64329-025-7'),
    ('Where Rivers Bend',               'Tara Quinn',      'Biography',      21.00,  15, '978-1-64329-026-4'),
    ('The Starling Conspiracy',         'Karl Brandt',     'Mystery',        16.99,  34, '978-1-64329-027-1'),
    ('Fermentation for Beginners',      'Lena Fischer',    'Cookbooks',      28.95,  22, '978-1-64329-028-8'),
    ('The Bone Orchard',                'Ruth Adler',      'Fantasy',        19.99,  28, '978-1-64329-029-5'),
    ('Letters Never Sent',              'Pablo Reyes',     'Fiction',        15.99,  41, '978-1-64329-030-1'),
    ('The Last Mapmaker',               'Nils Eriksen',    'History',        24.00,  13, '978-1-64329-031-8'),
    ('A Chorus of Crows',               'Zoe Almeida',     'Fantasy',        17.99,  36, '978-1-64329-032-5'),
    ('The Gentle Art of Leaving',       'Beth Calloway',   'Fiction',        16.50,  47, '978-1-64329-033-2'),
    ('Mountains of the Mind''s Eye',    'Stefan Wolf',     'Biography',      22.95,  17, '978-1-64329-034-9'),
    ('The Tide Pool Mysteries',         'Olga Petrova',    'Mystery',        14.99,  53, '978-1-64329-035-6'),
    ('Cooking for One, Well',           'Milo Grant',      'Cookbooks',      26.50,  24, '978-1-64329-036-3'),
    ('The Echo Chamber',                'Quinn Harper',    'Science Fiction',20.50,  30, '978-1-64329-037-0'),
    ('A Winter in Lisbon',              'Sofia Marino',    'Fiction',        18.50,  43, '978-1-64329-038-7'),
    ('The Disappearing Spoon',          'Alan Pierce',     'History',        23.50,  -3, '978-1-64329-039-4'),
    ('The Unwritten Cookbook',          'Milo Grant',      'Cookbooks',      NULL,   10, '978-1-64329-040-0');

-- ------------------------------------------------------------------
-- Orders: 100,000 generated rows over 2025-01-01 .. 2026-11-30,
-- plus 2 hand-written orphans (customer_id 999901 / 999902).
-- Totals start at 0 and are recomputed from order_items below,
-- so the stored total is always the true sum — except for the
-- three orders Lab 04 finds, which are wrong by exactly 1000.
-- ------------------------------------------------------------------
INSERT INTO orders (customer_id, order_date, status, total)
SELECT
    1 + floor(random() * 60)::int,
    TIMESTAMP '2025-01-01' + random() * INTERVAL '699 days',
    CASE WHEN random() < 0.55 THEN 'paid'
         WHEN random() < 0.90 THEN 'shipped'
         WHEN random() < 0.96 THEN 'refunded'
         ELSE 'cancelled' END,
    0
FROM generate_series(1, 100000) AS g(n);

INSERT INTO orders (customer_id, order_date, status, total) VALUES
    (999901, '2026-03-14 10:22:00+00', 'paid', 0),
    (999902, '2026-07-02 18:41:00+00', 'shipped', 0);

-- ------------------------------------------------------------------
-- Order items: 1-4 per order, product and quantity derived from
-- the order_id by arithmetic — deliberately deterministic, not
-- random(). (An earlier draft picked the product with random()
-- inside a LATERAL subquery; Postgres pulled that subquery up
-- out of the lateral join, so it was evaluated once instead of
-- once per row and the insert produced 0 rows. Deterministic
-- arithmetic on order_id has no such trap, and the seed is
-- reproducible on every load.)
-- Products 1-39 only: product 40 has a NULL price and unit_price
-- is NOT NULL, so it is never ordered (a fact Lab 04 notices).
-- ------------------------------------------------------------------
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
SELECT
    o.order_id,
    1 + ((o.order_id * 7 + g.n * 13) % 39),
    1 + ((o.order_id + g.n) % 3),
    p.price
FROM orders o
CROSS JOIN LATERAL generate_series(1, 1 + (o.order_id % 4)) AS g(n)
JOIN products p
  ON p.product_id = 1 + ((o.order_id * 7 + g.n * 13) % 39);

-- Recompute every order total from its items (the truth), then
-- break exactly three of them: the three lowest order_ids that
-- have items get a total 1000 too high.
UPDATE orders o
SET total = sub.sum
FROM (
    SELECT order_id, SUM(quantity * unit_price) AS sum
    FROM order_items GROUP BY order_id
) sub
WHERE o.order_id = sub.order_id;

UPDATE orders
SET total = total + 1000
WHERE order_id IN (
    SELECT o.order_id FROM orders o
    WHERE EXISTS (SELECT 1 FROM order_items i WHERE i.order_id = o.order_id)
    ORDER BY o.order_id LIMIT 3
);

-- ------------------------------------------------------------------
-- Reviews: 400 generated, then 4 hand-written bad ones.
-- ------------------------------------------------------------------
INSERT INTO reviews (product_id, customer_id, rating, review_text, created_at)
SELECT
    1 + floor(random() * 40)::int,
    CASE WHEN random() < 0.05 THEN NULL ELSE 1 + floor(random() * 60)::int END,
    1 + floor(random() * 5)::int,
    (ARRAY['Loved it, would buy again.',
           'Arrived quickly and well packed.',
           'A slow start but worth finishing.',
           'Not what I expected, but good.',
           'Bought a second copy as a gift.',
           'The binding fell apart after a week.',
           'Beautiful edition, great paper.',
           'Read it in one sitting.'])[1 + floor(random() * 8)::int],
    TIMESTAMP '2025-01-01' + random() * INTERVAL '699 days'
FROM generate_series(1, 400) AS g(n);

INSERT INTO reviews (product_id, customer_id, rating, review_text, created_at) VALUES
    (1,  1,  0,    'Rating system let me enter zero.',      '2026-02-10 09:00:00+00'),
    (2,  2,  6,    'Rating system let me enter six.',       '2026-05-21 12:30:00+00'),
    (3,  3,  NULL, 'Forgot to leave a star rating.',        '2026-08-15 17:45:00+00'),
    (4,  NULL, 5,  'Guest review, no account.',             '2026-09-01 08:15:00+00');

-- ------------------------------------------------------------------
-- Row counts after this file loads (asserted by tests/test_sql.py):
--   customers   60   (12 hand-written + 48 generated)
--   products    40
--   orders      100,002 (100,000 generated + 2 orphans)
--   order_items ~250,000 (1-4 per order; exact count is deterministic
--              — capture it from your run and put it
--              in tools/check-db.sh and the tests)
--   reviews     404  (400 generated + 4 hand-written)
-- ------------------------------------------------------------------
