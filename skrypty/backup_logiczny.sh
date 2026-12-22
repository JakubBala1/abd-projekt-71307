#!/bin/bash
set -euo pipefail
KATALOG=/var/backups/sklep/logiczne
DATA=$(date +%Y%m%d_%H%M%S)
mkdir -p "$KATALOG"
pg_dump -d sklep -F c -Z 6 -f "$KATALOG/sklep_$DATA.dump"
pg_dumpall --globals-only -f "$KATALOG/role_$DATA.sql"
pg_restore -l "$KATALOG/sklep_$DATA.dump" > /dev/null
find "$KATALOG" -type f -mtime +7 -delete
echo "$(date '+%F %T') kopia logiczna OK: sklep_$DATA.dump" >> /var/backups/sklep/backup.log
