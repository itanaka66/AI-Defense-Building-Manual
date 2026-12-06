echo "=== ROTATION FUNCTIONS ==="
grep -n -A45 -B5 -E 'def safe_open_current_alert_file|def open_initial_file|def save_state' \
  /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== ROTATION CALL SITES ==="
grep -n -A55 -B15 -E 'safe_open_current_alert_file|Switched to new alerts.json inode|State save failed during rotation' \
  /usr/local/lib/wazuh-collector/collector.py
