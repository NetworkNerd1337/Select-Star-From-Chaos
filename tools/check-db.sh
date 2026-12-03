#!/usr/bin/env bash
# check-db.sh — prove the reference database is healthy.
#
# Usage: bash tools/check-db.sh
# Expects the compose stack up and the schema + seed loaded
# (Lab 00). Prints PASS/FAIL per check and exits non-zero if
# anything fails. Labs 01-06 and the capstone all start by
# running this; if it is green, the database is in the state
# the lab expects.
#
# The row counts below are the seeded counts. They change after
# Lab 04 (the cleanup removes the duplicates and the orphans),
# so run this BEFORE Lab 04, or re-run data/reset.sql first.

set -u
cd "$(dirname "$0")/.."

# Connection settings — same as docker-compose.yml.
export PGHOST="${PGHOST:-localhost}"
export PGPORT="${PGPORT:-5432}"
export PGUSER="${PGUSER:-chaos}"
export PGDATABASE="${PGDATABASE:-chaosdb}"
export PGPASSWORD="${PGPASSWORD:-chaos}"

PASS=0
FAIL=0

check() {
    local name="$1"; shift
    if "$@" >/dev/null 2>&1; then
        echo "PASS: $name"; PASS=$((PASS + 1))
    else
        echo "FAIL: $name"; FAIL=$((FAIL + 1))
    fi
}

count_is() {
    local table="$1" expected="$2"
    local got
    got=$(psql -t -A -c "SELECT count(*) FROM $table;")
    [ "$got" = "$expected" ]
}

check "psql is installed" command -v psql
check "Postgres is accepting connections" pg_isready -h "$PGHOST" -p "$PGPORT"
check "can connect as chaos" psql -c "SELECT 1;"

db_exists() {
    [ "$(psql -t -A -c "SELECT count(*) FROM pg_database WHERE datname='chaosdb';")" = "1" ]
}

check "database chaosdb exists" db_exists
check "table customers exists" psql -c "\d customers"
check "table products exists" psql -c "\d products"
check "table orders exists" psql -c "\d orders"
check "table order_items exists" psql -c "\d order_items"
check "table reviews exists" psql -c "\d reviews"
check "customers has 60 rows" count_is customers 60
check "products has 40 rows" count_is products 40
check "orders has 100002 rows" count_is orders 100002
check "reviews has 404 rows" count_is reviews 404

echo
echo "$PASS passed, $FAIL failed."
[ "$FAIL" -eq 0 ]
