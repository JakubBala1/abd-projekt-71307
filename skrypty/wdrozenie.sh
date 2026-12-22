#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
install -d -o postgres -g postgres -m 750 /var/backups/sklep /var/backups/sklep/wal /var/backups/sklep/logiczne /var/backups/sklep/bazowe
install -d -m 755 /opt/sklep/skrypty
install -m 755 skrypty/backup_logiczny.sh skrypty/backup_bazowy.sh skrypty/odtworz.sh /opt/sklep/skrypty/
install -o postgres -g postgres -m 644 konfiguracja/sklep.conf /etc/postgresql/16/main/conf.d/sklep.conf
systemctl restart postgresql
sudo -u postgres psql -v ON_ERROR_STOP=1 -c "DROP DATABASE IF EXISTS sklep;" -c "CREATE DATABASE sklep;"
for f in 01_schemat 02_dane 03_logika 04_role; do
    sudo -u postgres psql -v ON_ERROR_STOP=1 -q -d sklep -f "sql/$f.sql"
done
sudo -u postgres crontab skrypty/crontab.txt
sudo -u postgres psql -d sklep -c "SHOW archive_mode;" -c "SHOW wal_level;" -c "SHOW archive_command;"
