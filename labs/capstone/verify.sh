#!/usr/bin/env bash
# verify.sh — Capstone: prove the incident is fixed.
#
# Usage: bash labs/capstone/verify.sh
# Expects the capstone fixed: duplicates merged, orphans
# re-pointed, totals recomputed, reviews restored, and the
# order-items index created and KEPT (this time the index
# stays — the incident report explains why).
#
# Prints PASS/FAIL per check and exits non-zero if anything
# fails. All 10 must pass.

set -u
cd "$(dirname "$0")/../.."

export PGHOST="${PGHOST:-localhost}"
export PGPORT="${PGPORT:-5432}"
export PGUSER="${PGUSER:-chaos}"
export PGDATABASE="${PGDATABASE:-chaosdb}"
export PGPASSWORD="${PGPASSWORD:-chaos}"

PASS=0
FAIL=0

check() {
    local name="$1" expected="$2" actual="$3"
    if [ "$actual" = "$expected" ]; then
        echo "PASS: $name ($actual)"; PASS=$((PASS + 1))
    else
        echo "FAIL: $name (got $actual, expected $expected)"; FAIL=$((FAIL + 1))
    fi
}

count() { psql -t -A -c "$1"; }

check "duplicate email groups" 0 \
    "$(count "SELECT count(*) FROM (SELECT lower(email) FROM customers WHERE email IS NOT NULL GROUP BY lower(email) HAVING count(*) > 1) d;")"

check "orphan orders" 0 \
    "$(count "SELECT count(*) FROM orders o LEFT JOIN customers c ON c.customer_id = o.customer_id WHERE c.customer_id IS NULL;")"

check "wrong totals" 0 \
    "$(count "SELECT count(*) FROM orders o LEFT JOIN (SELECT order_id, sum(quantity * unit_price) AS s FROM order_items GROUP BY order_id) i ON i.order_id = o.order_id WHERE o.total <> COALESCE(i.s, 0);")"

check "reviews restored and cleaned (402 rows)" 402 \
    "$(count "SELECT count(*) FROM reviews;")"

check "bad ratings" 0 \
    "$(count "SELECT count(*) FROM reviews WHERE rating IS NOT NULL AND (rating < 1 OR rating > 5);")"

check "customers (59)" 59 \
    "$(count "SELECT count(*) FROM customers;")"

check "orders (100003)" 100003 \
    "$(count "SELECT count(*) FROM orders;")"

check "order_items index exists" 1 \
    "$(count "SELECT count(*) FROM pg_indexes WHERE tablename = 'order_items' AND indexname = 'idx_items_order';")"

lookup_uses_index() {
    psql -t -A -c "EXPLAIN SELECT order_id, product_id FROM order_items WHERE order_id = 42424;" | grep -q "Index Scan"
}
if lookup_uses_index; then
    echo "PASS: single-order lookup uses the index"; PASS=$((PASS + 1))
else
    echo "FAIL: single-order lookup does not use the index"; FAIL=$((FAIL + 1))
fi

placeholder_exists() {
    [ "$(count "SELECT count(*) FROM customers WHERE first_name = 'Unknown';")" = "1" ]
}
if placeholder_exists; then
    echo "PASS: placeholder customer exists for the orphans"; PASS=$((PASS + 1))
else
    echo "FAIL: placeholder customer missing"; FAIL=$((FAIL + 1))
fi

echo
echo "$PASS passed, $FAIL failed out of 10."
[ "$FAIL" -eq 0 ]
