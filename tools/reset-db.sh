#!/usr/bin/env bash
# reset-db.sh — wipe the database and rebuild it from scratch.
#
# Usage: bash tools/reset-db.sh
# Runs data/reset.sql with psql from your laptop against the
# compose stack (same connection settings as tools/check-db.sh).
# Use it whenever a lab tells you to start from a clean, messy
# database — Lab 04 and the capstone both assume the seed data,
# duplicates and orphans included.
#
# WARNING: this deletes all data, including fixes you made in
# earlier labs. That is the point.

set -euo pipefail
cd "$(dirname "$0")/.."

export PGHOST="${PGHOST:-localhost}"
export PGPORT="${PGPORT:-5432}"
export PGUSER="${PGUSER:-chaos}"
export PGDATABASE="${PGDATABASE:-chaosdb}"
export PGPASSWORD="${PGPASSWORD:-chaos}"

psql -f data/reset.sql

echo "Database reset: schema + seed reloaded."
bash tools/check-db.sh
