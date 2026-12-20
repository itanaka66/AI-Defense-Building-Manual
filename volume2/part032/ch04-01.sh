# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 32 — Chapter 4: Preparing the Recovery
# Section: 4.1 Can the Collector's Checks and INSERT Statement Be Used?
# Run on: VM 220
# Script 1 of chapter 4 in this part

echo "===== EVENT EXTRACTION AND VALIDATION ====="
grep -n -A105 -B10 '^def extract_event' /usr/local/lib/wazuh-collector/collector.py
echo "===== INSERT AND DUPLICATE HANDLING ====="
grep -n -A28 -B5 '^INSERT_SQL\|^def process_line' /usr/local/lib/wazuh-collector/collector.py
