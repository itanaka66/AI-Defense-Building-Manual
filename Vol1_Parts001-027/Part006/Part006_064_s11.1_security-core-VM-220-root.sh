echo "=== FUNCTION DEFINITIONS ==="
grep -n '^def ' /tmp/wazuh-collector-step330-test.py

echo
echo "=== FILE AND STATE CONSTANTS ==="
grep -nE '^(ALERT_FILE|ALERT_DIR|STATE_FILE|POLL_INTERVAL|MAX_ALERT_LINE_BYTES|READ_CHUNK_BYTES)' \
  /tmp/wazuh-collector-step330-test.py

echo
echo "=== FILE OPEN AND SEEK OPERATIONS ==="
grep -nE 'open\(|\.seek\(|\.tell\(|fstat\(|\.stat\(' \
  /tmp/wazuh-collector-step330-test.py
