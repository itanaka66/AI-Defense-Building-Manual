echo "=== TEST SCRIPT ==="
python3 -m py_compile /tmp/wazuh-collector-hardening-test.py \
  && echo "TEST PY_COMPILE: PASS"

echo
echo "=== PRODUCTION SCRIPT SHA256 ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== PRODUCTION SERVICE ==="
systemctl is-active wazuh-collector.service

echo
echo "=== PRODUCTION RESTART COUNT ==="
systemctl show wazuh-collector.service -p NRestarts --value
