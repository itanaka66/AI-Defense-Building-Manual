# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 1: Deploying Read Position Validation to Production
# Section: 1.4 Restarting and Checking
# Run on: security-core VM 220 (root)
# Script 4 of chapter 1 in this part

systemctl restart wazuh-collector

echo "=== SERVICE STATUS ==="
systemctl show wazuh-collector \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p NRestarts \
  -p ExecMainStatus

echo
echo "=== RECENT JOURNAL ==="
journalctl -u wazuh-collector -n 30 --no-pager
