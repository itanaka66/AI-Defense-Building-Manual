# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 9: How Rotation Works and the Restart History
# Section: 9.2 Wazuh's Rotation Settings
# Run on: security-core VM 220 (root)
# Script 5 of chapter 9 in this part

echo "=== WAZUH INTERNAL LOG ROTATION RECORDS ==="
grep -iE 'rotat|compress|sign|alerts\.json|ossec-alerts' \
  /var/ossec/logs/ossec.log 2>/dev/null | tail -80

echo
echo "=== MONITORD JOURNAL ==="
journalctl --no-pager -u wazuh-manager \
  --since "2026-11-18 00:00:00" \
  --until "2026-11-19 00:00:00" 2>/dev/null \
  | grep -iE 'monitord|rotat|compress|alerts' | tail -60

echo
echo "=== ROTATED JSON FILES ==="
find /var/ossec/logs/alerts -type f \
  -name 'ossec-alerts-*.json*' \
  -printf '%TY-%Tm-%Td %TH:%TM:%TS | %i | %s | %p\n' \
  | sort
