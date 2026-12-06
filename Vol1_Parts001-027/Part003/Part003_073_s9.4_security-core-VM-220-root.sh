BACKUP=/usr/local/lib/wazuh-collector/collector.py.backup-before-duplicate-handling-20261118

if [ -e "$BACKUP" ]; then
    echo "ERROR: backup already exists; stopping"
    exit 1
fi

cp -a /usr/local/lib/wazuh-collector/collector.py "$BACKUP"

echo "===== BACKUP ====="
ls -l "$BACKUP"

echo
echo "===== SHA256 ====="
sha256sum \
  /usr/local/lib/wazuh-collector/collector.py \
  "$BACKUP"
