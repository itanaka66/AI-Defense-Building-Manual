systemctl reset-failed wazuh-platform-metrics.service

echo "===== RUN SYSTEMD SERVICE ====="
systemctl start wazuh-platform-metrics.service
echo "START_EXIT=$?"

echo "===== SERVICE RESULT ====="
systemctl show wazuh-platform-metrics.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus

echo "===== SERVICE LOG ====="
journalctl -u wazuh-platform-metrics.service -n 15 --no-pager

echo "===== METRICS FILE ====="
stat -c '%y %s bytes %n' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom
