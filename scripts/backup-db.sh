#!/bin/bash

set -euo pipefail
umask 077

DB="db_so_app"
BACKUP_DIR="/var/backups/mysql"
DATE=$(date +%Y-%m-%d_%H-%M-%S)
FILE="$BACKUP_DIR/${DB}_${DATE}.sql.gz"

TEMP_FILE=$(mktemp "$BACKUP_DIR/.backup.XXXXXX")
trap 'rm -f "$TEMP_FILE"' EXIT

/usr/bin/mysqldump --single-transaction --databases "$DB" \
    | /usr/bin/gzip > "$TEMP_FILE"

mv "$TEMP_FILE" "$FILE"

echo "$(date): Backup berhasil - $FILE"
