#!/usr/bin/env bash
set -euo pipefail

# ============================================================================
# SmartRecipe PostgreSQL Safe Restore Script (Pre-verified + Confirmation Guard)
# Usage: ./scripts/restore_db.sh backups/smartrecipe_YYYYMMDD_HHMMSS.dump
# ============================================================================

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
ENV_FILE="$PROJECT_DIR/.env"
CONTAINER_NAME="${CONTAINER_NAME:-smartrecipe_postgres}"

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <path-to-backup.dump>" >&2
  exit 1
fi

BACKUP_FILE="$1"
if [[ ! -f "$BACKUP_FILE" ]]; then
  echo "ERROR: Backup file not found: $BACKUP_FILE" >&2
  exit 1
fi

if [[ ! -f "$ENV_FILE" ]]; then
  echo "ERROR: .env file not found at $ENV_FILE" >&2
  exit 1
fi

POSTGRES_USER="$(grep -E '^POSTGRES_USER=' "$ENV_FILE" | tail -n 1 | cut -d'=' -f2- | tr -d '\r"' | tr -d "'")"
POSTGRES_DB="$(grep -E '^POSTGRES_DB=' "$ENV_FILE" | tail -n 1 | cut -d'=' -f2- | tr -d '\r"' | tr -d "'")"

if ! docker inspect -f '{{.State.Running}}' "$CONTAINER_NAME" 2>/dev/null | grep -q '^true$'; then
  echo "ERROR: Docker container '$CONTAINER_NAME' is not running." >&2
  exit 1
fi

echo "[1/3] Pre-verifying archive integrity before touching target database..."
docker exec -i "$CONTAINER_NAME" pg_restore --list < "$BACKUP_FILE" >/dev/null

echo ""
echo "WARNING: This will replace tables in '$POSTGRES_DB' (container: '$CONTAINER_NAME')"
echo "         with the contents of: $BACKUP_FILE"
read -r -p "Type RESTORE to continue: " CONFIRM
if [[ "$CONFIRM" != "RESTORE" ]]; then
  echo "Restore cancelled."
  exit 1
fi

echo "[2/3] Restoring backup atomically..."
docker exec -i "$CONTAINER_NAME" \
  pg_restore -U "$POSTGRES_USER" -d "$POSTGRES_DB" \
  --clean --if-exists --no-owner --no-privileges --single-transaction \
  < "$BACKUP_FILE"

echo "[3/3] Restore complete! Current table counts:"
docker exec "$CONTAINER_NAME" psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c \
  "SELECT schemaname, relname AS table_name, n_live_tup AS approx_rows FROM pg_stat_user_tables ORDER BY relname;"
