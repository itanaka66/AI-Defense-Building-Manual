# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 11: Activating the Fixes (Restart)
# Section: 11.3 Checks After the Restart
# Run on: security-core VM 220 (root)
# Script 4 of chapter 11 in this part

echo "=== SERVICE ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "=== LOGS SINCE RESTART ==="
journalctl -u wazuh-collector --since "2026-11-18 23:04:00" --no-pager

echo
echo "=== DATABASE CONNECTION MESSAGES ==="
journalctl -u wazuh-collector --since "2026-11-18 23:04:00" --no-pager \
  | grep -E 'PostgreSQL connection established|ERROR|WARNING|Duplicate alert|Invalid JSON|Alert rejected' \
  || true
