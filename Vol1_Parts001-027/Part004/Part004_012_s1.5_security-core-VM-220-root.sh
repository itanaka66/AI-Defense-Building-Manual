BACKUP="/usr/local/lib/wazuh-collector/collector.py.backup-pre-hardening-20261118"

if [ -e "$BACKUP" ]; then
    echo "ERROR: Backup already exists. No changes made."
    exit 1
fi

cp -a /usr/local/lib/wazuh-collector/collector.py "$BACKUP"

echo "===== BACKUP VERIFICATION ====="
sha256sum \
  /usr/local/lib/wazuh-collector/collector.py \
  "$BACKUP"

echo
stat -c '%n Owner=%U Group=%G Mode=%a Size=%s' "$BACKUP"
