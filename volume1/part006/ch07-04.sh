# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 7: Deploying the Recursive-Search Version to Production
# Section: 7.3 Restarting and Checking
# Run on: security-core VM 220 (root)
# Script 4 of chapter 7 in this part

systemctl restart wazuh-collector

echo "=== SERVICE STATUS ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p ExecMainStatus

echo
echo "=== RECENT SERVICE LOG ==="
journalctl -u wazuh-collector -n 20 --no-pager
