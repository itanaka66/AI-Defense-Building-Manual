# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 4: Changing It to Look at PID Files
# Section: 4.3 Restoring the Timer
# Run on: VM 220
# Script 5 of chapter 4 in this part

echo "===== TIMER DETAILS ====="
systemctl show wazuh-platform-metrics.timer \
  -p ActiveState -p SubState -p LastTriggerUSec \
  -p NextElapseUSecRealtime -p Result

echo "===== SERVICE RESULT ====="
systemctl show wazuh-platform-metrics.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus

echo "===== RECENT LOG ====="
journalctl -u wazuh-platform-metrics.service -n 12 --no-pager

echo "===== METRICS FILE ====="
stat -c '%y %s bytes %n' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom
