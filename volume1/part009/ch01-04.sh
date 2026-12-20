# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 1: Confirming the Stop and the First Cause
# Section: 1.3 Adding a Read ACL to alerts.json
# Run on: security-core VM 220 (root)
# Script 4 of chapter 1 in this part

echo "=== WAIT FOR AUTO RECOVERY ==="
sleep 15

echo
echo "=== COLLECTOR SERVICE ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p ExecMainStatus

echo
echo "=== RECENT COLLECTOR LOGS ==="
journalctl -u wazuh-collector --since "2 minutes ago" --no-pager \
  | grep -Ei 'started|connection|inserted|duplicate|error|warning' \
  | tail -25
