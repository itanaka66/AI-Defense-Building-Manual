echo "=== PRODUCTION SCRIPT ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== TEST SCRIPT ==="
sha256sum /tmp/wazuh-collector-hardening-test.py

echo
echo "=== PRODUCTION SERVICE ==="
systemctl is-active wazuh-collector.service

echo
echo "=== PRODUCTION FILE PERMISSIONS ==="
stat -c '%U:%G %a %s %n' \
  /usr/local/lib/wazuh-collector/collector.py
