echo "===== RUN UPDATED METRICS SCRIPT ====="
/usr/bin/python3 /usr/local/sbin/wazuh-platform-metrics.py
echo "SCRIPT_EXIT=$?"

echo "===== MANAGER METRICS ====="
grep -E '^wazuh_manager_' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom

echo "===== ENDPOINT METRICS ====="
grep -E '^wazuh_(indexer|dashboard|api)_' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom

echo "===== FILE UPDATE ====="
stat -c '%y %s bytes %n' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom
