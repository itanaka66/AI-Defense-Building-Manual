# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 9: The Cause of a Flood of Events and the Fix
# Section: 9.4 Confirming the Cause
# Run on: LXC 105 lxc-grafana (root)
# Script 7 of chapter 9 in this part

echo "=== UNIT DEFINITION ==="
systemctl cat prometheus-node-exporter-ipmitool-sensor.service

echo
echo "=== DEPENDENCY RELATIONSHIPS ==="
systemctl show prometheus-node-exporter-ipmitool-sensor.service \
  -p Requires -p Wants -p Requisite \
  -p Before -p After -p PartOf -p WantedBy \
  -p RequiredBy -p ConsistsOf
