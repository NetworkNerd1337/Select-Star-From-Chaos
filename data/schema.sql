-- schema.sql — Fern & Fable Books: the reference database.
--
-- Five tables, one small online bookstore. This schema is the same
-- for every lab in the series; the labs build on it in order.
--
-- Two deliberate gaps are baked into this schema on purpose. They
-- are real-world mistakes, and later labs find and fix them:
--
--   1. orders.customer_id has NO foreign key to customers. The
--      original application was written before the constraint
--      existed, and nobody ever added it. Lab 02 finds the
--      orphaned orders this allows; Lab 04 cleans them up and
--      adds the constraint.
--   2. reviews.rating has NO CHECK constraint. Nothing stops a
--      rating of 0 or 6 from getting in. Lab 04 finds the bad
--      rows and adds the constraint.
--
-- Run from the repo root:
--   psql "$DATABASE_URL" -f data/schema.sql
-- Or with the compose stack up:
--   docker compose exec -T postgres psql -U chaos -d chaosdb -f /dev/stdin < data/schema.sql
-- (Lab 00 shows both; tools/reset-db.sh does it for you.)

CREATE TABLE IF NOT EXISTS customers (
    customer_id SERIAL PRIMARY KEY,
    first_name  TEXT NOT NULL,
    last_name   TEXT NOT NULL,
    email       TEXT,              -- NULL allowed: some signups never gave one
    phone       TEXT,              -- free text: formats are inconsistent (Lab 04)
    city        TEXT,
    state       TEXT,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS products (
    product_id SERIAL PRIMARY KEY,
    title      TEXT NOT NULL,
    author     TEXT NOT NULL,
    category   TEXT NOT NULL,
    price      NUMERIC(10,2),     -- NULL allowed: one product was never priced
    stock      INTEGER NOT NULL DEFAULT 0,
    isbn       TEXT UNIQUE
);

CREATE TABLE IF NOT EXISTS orders (
    order_id    SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL, -- deliberately NO foreign key (see header)
    order_date  TIMESTAMPTZ NOT NULL DEFAULT now(),
    status      TEXT NOT NULL DEFAULT 'paid'
                CHECK (status IN ('paid', 'shipped', 'refunded', 'cancelled')),
    total       NUMERIC(10,2) NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id      INTEGER NOT NULL REFERENCES orders (order_id),
    product_id    INTEGER NOT NULL REFERENCES products (product_id),
    quantity      INTEGER NOT NULL CHECK (quantity > 0),
    unit_price    NUMERIC(10,2) NOT NULL
);

CREATE TABLE IF NOT EXISTS reviews (
    review_id   SERIAL PRIMARY KEY,
    product_id  INTEGER NOT NULL REFERENCES products (product_id),
    customer_id INTEGER REFERENCES customers (customer_id), -- NULL = guest review
    rating      INTEGER,           -- deliberately NO CHECK constraint (see header)
    review_text TEXT,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- What "healthy" looks like after the seed loads is documented in
-- docs/wiki/The-Reference-Database.md and checked by
-- tools/check-db.sh. Roughly: 60 customers, 40 products,
-- about 100,000 orders, about 250,000 order items, about 400
-- reviews — plus the deliberate mess described in data/seed.sql.
