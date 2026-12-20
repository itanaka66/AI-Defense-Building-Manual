# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 9: How Rotation Works and the Restart History
# Section: 9.2 Wazuh's Rotation Settings
# Run on: security-core VM 220 (root)
# Script 4 of chapter 9 in this part

echo "=== MONITORD ROTATION SETTINGS ==="
grep -n -B3 -A3 -E \
  '^monitord\.(day_wait|compress|rotate_log|size_rotate)=' \
  /var/ossec/etc/internal_options.conf

echo
echo "=== ANALYSISD ROTATION SETTINGS ==="
grep -n -B3 -A3 -E \
  '^analysisd\.min_rotate_interval=' \
  /var/ossec/etc/internal_options.conf

echo
echo "=== WAZUH MONITORD OPEN FILES ==="
MONITORD_PID=$(pgrep -xo wazuh-monitord)
echo "PID=$MONITORD_PID"
lsof -nP -p "$MONITORD_PID" 2>/dev/null \
  | grep -E 'alerts|ossec-alerts' || true

echo
echo "=== ALERT FILE OPEN HANDLES ==="
lsof -nP /var/ossec/logs/alerts/alerts.json 2>/dev/null || true
