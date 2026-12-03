#!/usr/bin/env bash
# backup.sh — Lab 06: take a backup of chaosdb.
#
# Usage: bash labs/06-backups-users-and-safety/backup.sh
# Writes a timestamped custom-format dump to backups/
# (for example, backups/chaosdb-20261203-143022.dump) using
# pg_dump -Fc. Custom format is compressed and lets
# pg_restore load a single table if you ever need to — the
# capstone needs exactly that.
#
# The backup contains the schema AND the data, including any
# constraints Lab 04 added. It does not contain the
# usernames/passwords from roles.sql (those live in the
# system catalogs, not in the database dump) — see the README.

set -euo pipefail
cd "$(dirname "$0")/../.."

export PGHOST="${PGHOST:-localhost}"
export PGPORT="${PGPORT:-5432}"
export PGUSER="${PGUSER:-chaos}"
export PGDATABASE="${PGDATABASE:-chaosdb}"
export PGPASSWORD="${PGPASSWORD:-chaos}"

mkdir -p backups
STAMP=$(date +%Y%m%d-%H%M%S)
FILE="backups/chaosdb-$STAMP.dump"

pg_dump -Fc -f "$FILE"

echo "Backup written: $FILE ($(du -h "$FILE" | cut -f1))"
echo "Tables in the backup:"
pg_restore -l "$FILE" | awk '/ TABLE / && !/TABLE DATA/ {print "  - " $NF}'
echo "Next: test it. A backup you have never restored is a"
echo "rumour, not a backup — Lab 06 step 3 restores this file."
