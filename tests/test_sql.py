"""Seed-fact tests for SELECT * FROM Chaos.

Runs the lab's own SQL against a live PostgreSQL and asserts
the numbers the lab READMEs promise. This is the test suite
the repo's CI runs (against a postgres service container)
and the suite a contributor runs locally after seeding.

Prerequisites (local):
    bash tools/reset-db.sh      # start from the clean seed
    pytest tests/

Connection comes from the environment, same as psql:
PGHOST (default localhost), PGPORT (5432), PGUSER (chaos),
PGDATABASE (chaosdb), PGPASSWORD (chaos).

Every test shells out to psql — the same tool learners use —
so there is no Python database driver to install. If psql is
not on PATH, every test fails with a clear error.
"""

import os
import subprocess

import pytest

ENV = {
    "PGHOST": os.environ.get("PGHOST", "localhost"),
    "PGPORT": os.environ.get("PGPORT", "5432"),
    "PGUSER": os.environ.get("PGUSER", "chaos"),
    "PGDATABASE": os.environ.get("PGDATABASE", "chaosdb"),
    "PGPASSWORD": os.environ.get("PGPASSWORD", "chaos"),
}


def scalar(sql):
    """Run one SQL statement and return its single value as text."""
    result = subprocess.run(
        ["psql", "-t", "-A", "-v", "ON_ERROR_STOP=1", "-c", sql],
        capture_output=True,
        text=True,
        env={**os.environ, **ENV},
        timeout=120,
    )
    assert result.returncode == 0, f"psql failed on {sql!r}: {result.stderr}"
    return result.stdout.strip()


# --- Seed counts -------------------------------------------------------

def test_customer_count():
    assert scalar("SELECT count(*) FROM customers;") == "60"


def test_product_count():
    assert scalar("SELECT count(*) FROM products;") == "40"


def test_order_count():
    assert scalar("SELECT count(*) FROM orders;") == "100002"


def test_order_item_count():
    assert scalar("SELECT count(*) FROM order_items;") == "250005"


def test_review_count():
    assert scalar("SELECT count(*) FROM reviews;") == "404"


# --- The deliberate mess (Lab 04's raw material) ------------------------

def test_duplicate_email_groups():
    assert scalar(
        "SELECT count(*) FROM (SELECT lower(email) FROM customers "
        "WHERE email IS NOT NULL GROUP BY lower(email) "
        "HAVING count(*) > 1) d;"
    ) == "2"


def test_orphan_orders():
    assert scalar(
        "SELECT count(*) FROM orders o LEFT JOIN customers c "
        "ON c.customer_id = o.customer_id "
        "WHERE c.customer_id IS NULL;"
    ) == "2"


def test_wrong_totals():
    assert scalar(
        "SELECT count(*) FROM orders o LEFT JOIN "
        "(SELECT order_id, sum(quantity * unit_price) AS s "
        "FROM order_items GROUP BY order_id) i "
        "ON i.order_id = o.order_id "
        "WHERE o.total <> COALESCE(i.s, 0);"
    ) == "3"


def test_bad_ratings():
    assert scalar(
        "SELECT count(*) FROM reviews "
        "WHERE rating IS NOT NULL AND (rating < 1 OR rating > 5);"
    ) == "2"


def test_null_price_product():
    assert scalar(
        "SELECT count(*) FROM products WHERE price IS NULL;"
    ) == "1"


def test_negative_stock_product():
    assert scalar(
        "SELECT count(*) FROM products WHERE stock < 0;"
    ) == "1"


# --- Lab 01 answers ------------------------------------------------------

def test_most_expensive_product():
    assert scalar(
        "SELECT max(price) FROM products;"
    ) == "31.00"


def test_mystery_count():
    assert scalar(
        "SELECT count(*) FROM products WHERE category = 'Mystery';"
    ) == "6"


def test_river_search():
    assert scalar(
        "SELECT count(*) FROM products "
        "WHERE title ILIKE '%river%';"
    ) == "3"


# --- Lab 02 answers ------------------------------------------------------

def test_never_ordered_product():
    assert scalar(
        "SELECT count(*) FROM products p "
        "LEFT JOIN order_items oi ON oi.product_id = p.product_id "
        "WHERE oi.product_id IS NULL;"
    ) == "1"


def test_never_ordered_customers():
    assert scalar(
        "SELECT count(*) FROM customers c "
        "LEFT JOIN orders o ON o.customer_id = c.customer_id "
        "WHERE o.order_id IS NULL;"
    ) == "0"


# --- Lab 03 answers ------------------------------------------------------

def test_top_product_revenue():
    assert scalar(
        "SELECT max(rev) FROM (SELECT sum(quantity * unit_price) "
        "AS rev FROM order_items GROUP BY product_id) t;"
    ) == "528907.50"


def test_september_revenue():
    assert scalar(
        "SELECT sum(quantity * unit_price) FROM order_items oi "
        "JOIN orders o ON o.order_id = oi.order_id "
        "WHERE o.order_date >= DATE '2026-09-01' "
        "AND o.order_date < DATE '2026-10-01';"
    ) == "447959.44"


def test_top_category_revenue():
    assert scalar(
        "SELECT max(rev) FROM (SELECT p.category, "
        "sum(oi.quantity * oi.unit_price) AS rev "
        "FROM order_items oi JOIN products p "
        "ON p.product_id = oi.product_id "
        "GROUP BY p.category) t;"
    ) == "2739821.95"


# --- Schema shape (the deliberate gaps) ----------------------------------

def test_five_tables_exist():
    assert scalar(
        "SELECT count(*) FROM information_schema.tables "
        "WHERE table_schema = 'public' "
        "AND table_name IN ('customers', 'products', 'orders', "
        "'order_items', 'reviews');"
    ) == "5"


def test_orders_has_no_fk_to_customers():
    """The seed deliberately has NO foreign key on
    orders.customer_id — that is why orphans are possible."""
    assert scalar(
        "SELECT count(*) FROM pg_constraint "
        "WHERE conrelid = 'orders'::regclass "
        "AND contype = 'f' "
        "AND confrelid = 'customers'::regclass;"
    ) == "0"


def test_reviews_has_no_rating_check():
    """The seed deliberately has NO CHECK on reviews.rating —
    that is why a rating of 6 got in."""
    assert scalar(
        "SELECT count(*) FROM pg_constraint "
        "WHERE conrelid = 'reviews'::regclass "
        "AND contype = 'c';"
    ) == "0"


if __name__ == "__main__":
    raise SystemExit(pytest.main([__file__, "-v"]))
