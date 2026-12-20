# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 4: Ingesting the 19th and Returning to Normal Collection
# Section: 4.3 Checking for Errors After the Return
# Run on: security-core VM 220 (root)
# Script 3 of chapter 4 in this part

echo "=== COLLECTOR SERVICE ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p ExecMainStatus

echo
echo "=== COLLECTOR LOGS (LAST 10 MINUTES) ==="
journalctl -u wazuh-collector --since "10 minutes ago" --no-pager \
  | tail -100

echo
echo "=== RECENT ERRORS ==="
journalctl -u wazuh-collector --since "10 minutes ago" --no-pager \
  | grep -iE 'error|exception|traceback|failed|critical|permission denied' \
  | tail -50 || true
