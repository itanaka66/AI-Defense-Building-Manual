python3 /usr/local/sbin/wazuh-collector-metrics.py
echo "SCRIPT_EXIT=$?"
echo "===== METRICS FILE ====="
stat -c '%A %U:%G size=%s %n' /var/lib/prometheus/node-exporter/wazuh_collector.prom
cat /var/lib/prometheus/node-exporter/wazuh_collector.prom
echo "===== PROMETHEUS READ ACCESS ====="
runuser -u prometheus -- test -r /var/lib/prometheus/node-exporter/wazuh_collector.prom
echo "PROMETHEUS_READ_EXIT=$?"
