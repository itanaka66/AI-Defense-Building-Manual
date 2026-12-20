# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 9: The Cause of a Flood of Events and the Fix
# Section: 9.4 Confirming the Cause
# Run on: LXC 105 lxc-grafana (root)
# Script 8 of chapter 9 in this part

echo "=== TIMER DEFINITION ==="
systemctl cat prometheus-node-exporter-ipmitool-sensor.timer

echo
echo "=== TIMER STATE ==="
systemctl show prometheus-node-exporter-ipmitool-sensor.timer \
  -p LoadState -p ActiveState -p SubState \
  -p Triggers -p TriggeredBy -p OnCalendar -p OnUnitActiveSec

echo
echo "=== NODE EXPORTER STATE ==="
systemctl show prometheus-node-exporter.service \
  -p LoadState -p ActiveState -p SubState -p MainPID
