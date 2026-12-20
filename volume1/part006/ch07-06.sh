# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 7: Deploying the Recursive-Search Version to Production
# Section: 7.3 Restarting and Checking
# Run on: security-core VM 220 (root)
# Script 6 of chapter 7 in this part

echo "=== RECENT COLLECTOR LOG ==="
journalctl -u wazuh-collector -n 40 --no-pager

echo
echo "=== SERVICE STATUS ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p ExecMainStatus

echo
echo "=== STATE FILE METADATA ==="
stat -c '%U:%G %a %s bytes %y' \
  /var/lib/wazuh-collector/state.json
