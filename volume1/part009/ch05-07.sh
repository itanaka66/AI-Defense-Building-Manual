# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 5: Checking That the SOC Platform Is Running
# Section: 5.4 Wazuh Manager Errors and Warnings
# Run on: security-core VM 220 (root)
# Script 7 of chapter 5 in this part

echo "=== WAZUH MANAGER RECENT ERRORS ==="
journalctl -u wazuh-manager --since "30 minutes ago" \
  --no-pager -p err

echo
echo "=== WAZUH MANAGER RECENT WARNINGS ==="
journalctl -u wazuh-manager --since "30 minutes ago" \
  --no-pager -p warning | tail -30
