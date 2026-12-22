#!/bin/bash
set -euo pipefail
KATALOG=/var/backups/sklep/bazowe
DATA=$(date +%Y%m%d_%H%M%S)
mkdir -p "$KATALOG"
pg_basebackup -D "$KATALOG/base_$DATA" -F t -z -X stream -c fast -l "base_$DATA"
psql -d postgres -Atc "SELECT pg_switch_wal();" > /dev/null
find "$KATALOG" -mindepth 1 -maxdepth 1 -type d -mtime +14 -exec rm -rf {} +
echo "$(date '+%F %T') kopia bazowa OK: base_$DATA" >> /var/backups/sklep/backup.log
