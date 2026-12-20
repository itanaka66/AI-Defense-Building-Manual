# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 4: Changing It to Look at PID Files
# Section: 4.2 Testing the Fixed Script
# Run on: VM 220
# Script 3 of chapter 4 in this part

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
