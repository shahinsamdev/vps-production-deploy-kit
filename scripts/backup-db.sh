#!/usr/bin/env bash
set -euo pipefail

# Automated compressed PostgreSQL backup with retention pruning
# Recommended cron (daily at 03:00 UTC):
# 0 3 * * * cd /home/deploy/app && bash scripts/backup-db.sh >> /var/log/db-backup.log 2>&1

if [ ! -f .env ]; then
  echo "Error: .env file not found."
  exit 1
fi

set -a
source .env
set +a

BACKUP_DIR="./backups"
RETENTION_DAYS="${BACKUP_RETENTION_DAYS:-14}"
TIMESTAMP="$(date -u +%Y%m%d_%H%M%S)"
BACKUP_FILE="${BACKUP_DIR}/${POSTGRES_DB}_${TIMESTAMP}.sql.gz"

mkdir -p "$BACKUP_DIR"

echo "[$(date -u)] Starting backup for database '${POSTGRES_DB}'..."
docker compose exec -T postgres pg_dump -U "$POSTGRES_USER" "$POSTGRES_DB" | gzip > "$BACKUP_FILE"

echo "[$(date -u)] Backup saved to ${BACKUP_FILE} ($(du -h "$BACKUP_FILE" | cut -f1))"

echo "[$(date -u)] Pruning backups older than ${RETENTION_DAYS} days..."
find "$BACKUP_DIR" -type f -name "*.sql.gz" -mtime +"$RETENTION_DAYS" -delete

echo "[$(date -u)] Backup completed successfully."
