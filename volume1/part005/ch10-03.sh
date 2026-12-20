# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 10: Redeploying and Checking Operation
# Section: 10.2 Checks Before Startup, and Starting
# Run on: security-core VM 220 (root)
# Script 3 of chapter 10 in this part

systemctl start wazuh-collector.service

sleep 3

echo "=== SERVICE STATUS ==="
systemctl is-active wazuh-collector.service

echo
echo "=== SERVICE DETAILS ==="
systemctl show wazuh-collector.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p NRestarts \
  -p ExecMainStatus

echo
echo "=== RECENT JOURNAL ==="
journalctl -u wazuh-collector.service -n 20 --no-pager
