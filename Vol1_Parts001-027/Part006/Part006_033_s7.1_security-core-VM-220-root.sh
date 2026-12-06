echo "=== PRODUCTION SHA256 ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== TEST CANDIDATE SHA256 ==="
sha256sum /tmp/wazuh-collector-rotation-test.py

echo
echo "=== CODE DIFF ==="
diff -u \
  /usr/local/lib/wazuh-collector/collector.py \
  /tmp/wazuh-collector-rotation-test.py

echo
echo "=== PRODUCTION SERVICE ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts
