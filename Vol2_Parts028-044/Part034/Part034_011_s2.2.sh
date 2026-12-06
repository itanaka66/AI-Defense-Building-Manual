echo "===== RUN PLATFORM METRICS ====="
/usr/bin/python3 /usr/local/sbin/wazuh-platform-metrics.py
echo "SCRIPT_EXIT=$?"

echo "===== GENERATED METRICS ====="
cat /var/lib/prometheus/node-exporter/wazuh_platform.prom

echo "===== FILE PERMISSIONS ====="
stat -c '%A %U:%G %s bytes %n' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom
