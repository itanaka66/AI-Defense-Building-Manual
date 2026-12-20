# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 9: The Cause of a Flood of Events and the Fix
# Section: 9.4 Confirming the Cause
# Run on: LXC 105 lxc-grafana (root)
# Script 6 of chapter 9 in this part

echo "=== SERVICE STATE ==="
systemctl show prometheus-node-exporter-ipmitool-sensor.service \
  -p LoadState \
  -p ActiveState \
  -p SubState \
  -p Result \
  -p ExecMainCode \
  -p ExecMainStatus \
  -p NRestarts

echo
echo "=== RECENT SERVICE LOGS ==="
journalctl -u prometheus-node-exporter-ipmitool-sensor.service \
  --since "30 minutes ago" \
  --no-pager -n 30 -o short-iso
