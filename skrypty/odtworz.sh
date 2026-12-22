#!/bin/bash
set -euo pipefail
KOPIA=${1:?Podaj katalog kopii bazowej}
CEL=${2:-}
DANE=/var/lib/postgresql/16/main
CONF=/etc/postgresql/16/main/conf.d/odtwarzanie.conf

systemctl stop postgresql
if [ -d "$DANE" ]; then
    mv "$DANE" "${DANE}_uszkodzony_$(date +%Y%m%d_%H%M%S)"
fi
install -d -o postgres -g postgres -m 700 "$DANE"
sudo -u postgres tar -xzf "$KOPIA/base.tar.gz" -C "$DANE"
sudo -u postgres tar -xzf "$KOPIA/pg_wal.tar.gz" -C "$DANE/pg_wal"
sudo -u postgres touch "$DANE/recovery.signal"

echo "restore_command = 'cp /var/backups/sklep/wal/%f %p'" > "$CONF"
if [ -n "$CEL" ]; then
    echo "recovery_target_time = '$CEL'" >> "$CONF"
    echo "recovery_target_action = 'promote'" >> "$CONF"
fi
chown postgres:postgres "$CONF"

systemctl start postgresql
until [ "$(sudo -u postgres psql -Atc 'SELECT pg_is_in_recovery();' 2>/dev/null)" = "f" ]; do
    sleep 1
done
rm -f "$CONF"
systemctl reload postgresql
sudo -u postgres psql -Atc "SELECT 'Odtwarzanie zakonczone, timeline: ' || timeline_id FROM pg_control_checkpoint();"
