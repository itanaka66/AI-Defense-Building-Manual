# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 4: Ingesting the 19th and Returning to Normal Collection
# Section: 4.3 Checking for Errors After the Return
# Run on: security-core VM 220 (root)
# Script 4 of chapter 4 in this part

echo "=== LOGS AFTER RECOVERY ==="
journalctl -u wazuh-collector \
  --since "2026-11-20 04:44:17" \
  --no-pager

echo
echo "=== ERRORS AFTER RECOVERY ==="
journalctl -u wazuh-collector \
  --since "2026-11-20 04:44:17" \
  --no-pager \
  | grep -iE 'error|exception|traceback|failed|critical|permission denied' \
  || echo "No errors after recovery"

echo
echo "=== CURRENT SERVICE ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts
