#!/usr/bin/env bash
# check-env.sh — prove your laptop is ready for the labs.
#
# Usage: bash labs/00-setup/check-env.sh
# Prints PASS/FAIL for exactly 10 checks and exits non-zero if
# any fail. Run it after Lab 00's install steps; every later lab
# assumes these 10 pass.

set -u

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

# 1. Docker is installed.
check "Docker is installed (docker --version)" docker --version

# 2. The Docker daemon answers.
check "Docker daemon is running (docker info)" docker info

# 3. Docker Compose is available (v2 plugin or standalone).
check "Docker Compose is available" docker compose version

# 4. psql, the Postgres client, is installed.
check "psql is installed (psql --version)" psql --version

# 5. The compose file is valid.
check "docker-compose.yml parses" docker compose config -q

# 6. The chaos-postgres container is running.
container_running() {
    [ "$(docker inspect -f '{{.State.Running}}' chaos-postgres 2>/dev/null)" = "true" ]
}
check "chaos-postgres container is running" container_running

# 7. Postgres inside the container is accepting connections.
check "Postgres is ready (pg_isready via container)" \
    docker exec chaos-postgres pg_isready -U chaos -d chaosdb

# 8. psql on your laptop can connect over TCP.
check "psql connects to localhost:5432" \
    env PGPASSWORD=chaos psql -h localhost -U chaos -d chaosdb -c "SELECT 1;"

# 9. All five tables exist.
tables_exist() {
    local count
    count=$(PGPASSWORD=chaos psql -h localhost -U chaos -d chaosdb -t -A -c \
        "SELECT count(*) FROM information_schema.tables
          WHERE table_schema = 'public'
            AND table_name IN ('customers','products','orders','order_items','reviews');")
    [ "$count" = "5" ]
}
check "all five tables exist" tables_exist

# 10. The seed data loaded (orders > 1000 rows).
seed_loaded() {
    local count
    count=$(PGPASSWORD=chaos psql -h localhost -U chaos -d chaosdb -t -A -c \
        "SELECT count(*) FROM orders;")
    [ "$count" -gt 1000 ]
}
check "seed data loaded (orders > 1000 rows)" seed_loaded

echo
echo "$PASS passed, $FAIL failed out of 10."
[ "$FAIL" -eq 0 ]
