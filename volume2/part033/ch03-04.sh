# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 33 — Chapter 3: Running It Every 15 Seconds
# Section: 3.3 Enabling It
# Run on: VM 220
# Script 4 of chapter 3 in this part

echo "===== METRICS SERVICE ====="
systemctl status wazuh-collector-metrics.service --no-pager -l
echo "===== TIMER PROPERTIES ====="
systemctl show wazuh-collector-metrics.timer \
  -p ActiveState -p SubState -p LastTriggerUSec \
  -p NextElapseUSecRealtime -p NextElapseUSecMonotonic
echo "===== RECENT JOURNAL ====="
journalctl -u wazuh-collector-metrics.service -n 20 --no-pager
