echo "=== PRODUCTION SHA256 ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== TEST SHA256 ==="
sha256sum /tmp/wazuh-collector-hardening-test.py

echo
echo "=== DIFF SUMMARY ==="
diff -u \
  /usr/local/lib/wazuh-collector/collector.py \
  /tmp/wazuh-collector-hardening-test.py \
  | diffstat 2>/dev/null || true

echo
echo "=== PRODUCTION SERVICE ==="
systemctl is-active wazuh-collector.service
systemctl show wazuh-collector.service -p NRestarts
