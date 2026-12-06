pct exec 109 -- bash -c '
set -e

BACKUP="/usr/local/sbin/postgresql-wazuh-filter.py.backup-ip-$(date +%Y%m%d-%H%M%S)"

cp -a /usr/local/sbin/postgresql-wazuh-filter.py "$BACKUP"

echo "===== BACKUP CREATED ====="
stat -c "%U:%G %a %n" "$BACKUP"

echo
echo "===== ORIGINAL SCRIPT CHECKSUM ====="
sha256sum /usr/local/sbin/postgresql-wazuh-filter.py "$BACKUP"
'
