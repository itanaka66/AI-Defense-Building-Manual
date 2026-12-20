# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 8: Deploying to Production and a Startup Problem
# Section: 8.5 Restarting, and the Startup Failure
# Run on: security-core VM 220 (root)
# Script 10 of chapter 8 in this part

echo "=== SYSTEMD STATUS ==="
systemctl status wazuh-collector --no-pager -l

echo
echo "=== SERVICE PROPERTIES ==="
systemctl show wazuh-collector \
  -p ActiveState \
  -p SubState \
  -p Result \
  -p MainPID \
  -p NRestarts \
  -p ExecMainStatus

echo
echo "=== RECENT JOURNAL ==="
journalctl -u wazuh-collector -n 60 --no-pager -o short-iso
