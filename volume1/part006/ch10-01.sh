# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 10: Sorting Out the Cause of the Restart Loop
# Section: 10.1 systemd's Restart Settings
# Run on: security-core VM 220 (root)
# Script 1 of chapter 10 in this part

echo "=== COLLECTOR RESTART POLICY ==="
systemctl show wazuh-collector \
  -p Restart \
  -p RestartSec \
  -p StartLimitIntervalUSec \
  -p StartLimitBurst \
  -p NRestarts

echo
echo "=== SERVICE UNIT ==="
systemctl cat wazuh-collector
