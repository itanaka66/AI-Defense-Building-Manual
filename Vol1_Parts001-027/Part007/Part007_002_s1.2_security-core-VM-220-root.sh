echo "=== PRODUCTION ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== BACKUP ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py.backup-before-recursive-rotation-20261119

echo
echo "=== TEST CANDIDATE ==="
sha256sum /tmp/wazuh-collector-step330-test.py

echo
echo "=== FILE PERMISSIONS ==="
stat -c '%n | %U:%G | %a | %s bytes' \
  /usr/local/lib/wazuh-collector/collector.py \
  /usr/local/lib/wazuh-collector/collector.py.backup-before-recursive-rotation-20261119 \
  /tmp/wazuh-collector-step330-test.py
