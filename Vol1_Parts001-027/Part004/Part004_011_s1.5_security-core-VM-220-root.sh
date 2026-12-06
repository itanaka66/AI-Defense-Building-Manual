echo "===== COLLECTOR BACKUP ====="
stat -c 'Owner=%U Group=%G Mode=%a Size=%s Modified=%y' \
  /usr/local/lib/wazuh-collector/collector.py.backup-before-duplicate-handling-20261118

echo
echo "===== BACKUP SHA256 ====="
sha256sum \
  /usr/local/lib/wazuh-collector/collector.py.backup-before-duplicate-handling-20261118

echo
echo "===== CURRENT SOURCE SHA256 ====="
sha256sum \
  /usr/local/lib/wazuh-collector/collector.py
