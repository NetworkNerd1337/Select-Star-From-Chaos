#!/usr/bin/env bash
# measure.sh — Lab 05: measure the index, don't guess it.
#
# Usage: bash labs/05-indexes-and-performance/measure.sh
# Runs the pgbench load test from benchmark.pgbench WITHOUT
# the index, creates the index, runs it again WITH the index,
# then drops the index — and prints both throughputs so the
# difference is a number, not a feeling.
#
# pgbench ships with the PostgreSQL server package, not the
# client: if `pgbench` is not on your laptop, this script runs
# it inside the container instead (the server binaries live
# there). Either way the numbers are real.

set -euo pipefail
cd "$(dirname "$0")"

export PGHOST="${PGHOST:-localhost}"
export PGPORT="${PGPORT:-5432}"
export PGUSER="${PGUSER:-chaos}"
export PGDATABASE="${PGDATABASE:-chaosdb}"
export PGPASSWORD="${PGPASSWORD:-chaos}"

if command -v pgbench >/dev/null 2>&1; then
    PGBENCH=(pgbench -h "$PGHOST" -U "$PGUSER" -d "$PGDATABASE")
    SCRIPT="benchmark.pgbench"
else
    echo "pgbench is not on your laptop — running it inside the container."
    docker cp benchmark.pgbench chaos-postgres:/tmp/benchmark.pgbench
    PGBENCH=(docker compose -f ../../docker-compose.yml exec -T postgres pgbench -h localhost -U "$PGUSER" -d "$PGDATABASE")
    SCRIPT="/tmp/benchmark.pgbench"
fi

run_bench() {
    "${PGBENCH[@]}" -c 4 -j 2 -T 15 -f "$SCRIPT" --no-vacuum 2>&1 \
        | grep -E "tps|latency average"
}

echo "=== WITHOUT index on order_items(order_id) ==="
run_bench

echo
echo "Creating the index..."
psql -q -c "CREATE INDEX idx_items_order ON order_items (order_id);"
psql -c "SELECT pg_size_pretty(pg_relation_size('idx_items_order')) AS index_size;"

echo
echo "=== WITH index on order_items(order_id) ==="
run_bench

echo
echo "Dropping the index again (Lab 05 is about measuring, not keeping)..."
psql -q -c "DROP INDEX idx_items_order;"
echo "Done. The index is gone; the database is back to its seeded state."
