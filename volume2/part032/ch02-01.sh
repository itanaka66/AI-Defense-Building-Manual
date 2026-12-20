# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 32 — Chapter 2: Partial Lines at Switching
# Section: 2.1 How Partial Lines Are Handled
# Run on: VM 220
# Script 1 of chapter 2 in this part

echo "===== ROTATION AND INCOMPLETE-LINE HANDLING ====="
grep -n -A100 -B25 -E 'def read_alert_line|Incomplete alert line discarded at rotation|read_alert_line\(' /usr/local/lib/wazuh-collector/collector.py
