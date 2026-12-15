#!/usr/bin/env bash
set -euo pipefail

# ============================================================================
# SmartRecipe PostgreSQL Safe Backup Script (Read-Only pg_dump + Integrity Check)
# Usage: ./scripts/backup_db.sh
# Optional env: BACKUP_KEEP_COUNT=14 CONTAINER_NAME=smartrecipe_postgres
# ============================================================================

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
ENV_FILE="$PROJECT_DIR/.env"
BACKUP_DIR="$PROJECT_DIR/backups"
CONTAINER_NAME="${CONTAINER_NAME:-smartrecipe_postgres}"
BACKUP_KEEP_COUNT="${BACKUP_KEEP_COUNT:-14}"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "ERROR: .env file not found at $ENV_FILE" >&2
  exit 1
fi

# Safely load POSTGRES_USER and POSTGRES_DB from .env
POSTGRES_USER="$(grep -E '^POSTGRES_USER=' "$ENV_FILE" | tail -n 1 | cut -d'=' -f2- | tr -d '\r"' | tr -d "'")"
POSTGRES_DB="$(grep -E '^POSTGRES_DB=' "$ENV_FILE" | tail -n 1 | cut -d'=' -f2- | tr -d '\r"' | tr -d "'")"

if [[ -z "$POSTGRES_USER" || -z "$POSTGRES_DB" ]]; then
  echo "ERROR: POSTGRES_USER or POSTGRES_DB missing in .env" >&2
  exit 1
fi

if ! docker inspect -f '{{.State.Running}}' "$CONTAINER_NAME" 2>/dev/null | grep -q '^true$'; then
  echo "ERROR: Docker container '$CONTAINER_NAME' is not running." >&2
  exit 1
fi

mkdir -p "$BACKUP_DIR"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
BACKUP_FILE="$BACKUP_DIR/smartrecipe_${TIMESTAMP}.dump"

echo "[1/3] Creating compressed PostgreSQL backup from '$CONTAINER_NAME'..."
docker exec "$CONTAINER_NAME" \
  pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Fc --no-owner --no-privileges \
  > "$BACKUP_FILE"

if [[ ! -s "$BACKUP_FILE" ]]; then
  echo "ERROR: Backup file is empty! Removing $BACKUP_FILE" >&2
  rm -f "$BACKUP_FILE"
  exit 1
fi

echo "[2/3] Verifying backup archive integrity via pg_restore --list..."
TABLE_DATA_LINES="$(docker exec -i "$CONTAINER_NAME" pg_restore --list < "$BACKUP_FILE" | grep 'TABLE DATA' || true)"
if [[ -z "$TABLE_DATA_LINES" ]]; then
  echo "ERROR: Backup verification failed (no TABLE DATA entries found)." >&2
  exit 1
fi

FILE_SIZE="$(ls -lh "$BACKUP_FILE" | awk '{print $5}')"
echo "[3/3] Backup verified successfully!"
echo "  File : $BACKUP_FILE ($FILE_SIZE)"
echo "  Tables backed up:"
echo "$TABLE_DATA_LINES" | sed 's/^/    /'

# Rotate oldest backups only if count exceeds BACKUP_KEEP_COUNT (never deletes the newest backup)
BACKUP_COUNT="$(ls -1 "$BACKUP_DIR"/smartrecipe_*.dump 2>/dev/null | wc -l | tr -d ' ')"
if [[ "$BACKUP_COUNT" -gt "$BACKUP_KEEP_COUNT" ]]; then
  ls -1t "$BACKUP_DIR"/smartrecipe_*.dump | tail -n +"$((BACKUP_KEEP_COUNT + 1))" | while IFS= read -r old_file; do
    echo "  Rotating old backup: $old_file"
    rm -f "$old_file"
  done
fi
