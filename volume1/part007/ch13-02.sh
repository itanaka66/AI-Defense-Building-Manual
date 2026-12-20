# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 13: Failed Saves at Rotation and Final Checks
# Section: 13.2 Checking the Rotation Processing
# Run on: security-core VM 220 (root)
# Script 2 of chapter 13 in this part

echo "=== ROTATION FUNCTIONS ==="
grep -n -A45 -B5 -E 'def safe_open_current_alert_file|def open_initial_file|def save_state' \
  /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== ROTATION CALL SITES ==="
grep -n -A55 -B15 -E 'safe_open_current_alert_file|Switched to new alerts.json inode|State save failed during rotation' \
  /usr/local/lib/wazuh-collector/collector.py
