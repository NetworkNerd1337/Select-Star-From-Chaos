#!/usr/bin/env bash
# restore.sh — Lab 06: restore chaosdb from a backup file.
#
# Usage: bash labs/06-backups-users-and-safety/restore.sh <dump-file>
#   e.g. bash labs/06-backups-users-and-safety/restore.sh backups/chaosdb-20261203-143022.dump
#
# Drops the chaosdb database, recreates it empty, and loads
# the dump with pg_restore. The drop and create connect to the
# maintenance database (postgres), not to chaosdb — you cannot
# drop a database you are connected to.
#
# WARNING: this deletes the live database and replaces it with
# whatever is in the dump. That is the point of a restore, and
# it is why Lab 06 takes the backup first. If the restore
# fails halfway, run bash tools/reset-db.sh to get back to
# the seed.

set -euo pipefail
cd "$(dirname "$0")/../.."

DUMP="${1:?usage: restore.sh <dump-file>}"
[ -f "$DUMP" ] || { echo "No such file: $DUMP" >&2; exit 1; }

export PGHOST="${PGHOST:-localhost}"
export PGPORT="${PGPORT:-5432}"
export PGUSER="${PGUSER:-chaos}"
export PGPASSWORD="${PGPASSWORD:-chaos}"

echo "Dropping chaosdb..."
PGDATABASE=postgres dropdb --if-exists chaosdb

echo "Recreating chaosdb..."
PGDATABASE=postgres createdb --owner=chaos chaosdb

echo "Restoring from $DUMP ..."
pg_restore -d chaosdb "$DUMP"

echo "Restore complete."
bash tools/check-db.sh
