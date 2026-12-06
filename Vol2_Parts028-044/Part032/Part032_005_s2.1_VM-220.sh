echo "===== ROTATION AND INCOMPLETE-LINE HANDLING ====="
grep -n -A100 -B25 -E 'def read_alert_line|Incomplete alert line discarded at rotation|read_alert_line\(' /usr/local/lib/wazuh-collector/collector.py
