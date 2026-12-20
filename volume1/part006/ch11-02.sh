# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 11: Validating the Read Position at Startup
# Section: 11.1 Creating a Test Copy
# Run on: security-core VM 220 (root)
# Script 2 of chapter 11 in this part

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
