pct exec 109 -- bash -c '
set -e

FILE=/etc/postgresql/17/main/pg_hba.conf
BACKUP="${FILE}.backup-wazuh-$(date +%Y%m%d-%H%M%S)"

cp -a "$FILE" "$BACKUP"

echo "===== BACKUP CREATED ====="
stat -c "%U:%G %a %s %n" "$BACKUP"

echo
echo "===== SHA256 ====="
sha256sum "$FILE" "$BACKUP"
'
