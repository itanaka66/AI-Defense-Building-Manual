echo "=== PRODUCTION COLLECTOR ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== TEST COLLECTOR ==="
sha256sum /tmp/wazuh-collector-hardening-test.py

echo
echo "=== PRODUCTION SERVICE ==="
systemctl is-active wazuh-collector.service

echo
echo "=== PRODUCTION STATE ==="
stat -c 'owner=%U:%G mode=%a size=%s modified=%y' \
  /var/lib/wazuh-collector/state.json
