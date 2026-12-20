# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 2: Reconciling Wazuh and the DB Event by Event
# Section: 2.1 The Collector's Running State and Read Position
# Run on: security-core VM 220 (root)
# Script 1 of chapter 2 in this part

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

echo
echo "=== STATE FILE METADATA ==="
stat -c '%n | %U:%G | %a | %s bytes | modified=%y' \
  /var/lib/wazuh-collector/state.json
