# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 10: Sorting Out the Cause of the Restart Loop
# Section: 10.2 The Structure of Startup Processing
# Run on: security-core VM 220 (root)
# Script 3 of chapter 10 in this part

echo "=== RUN FUNCTION: INITIALIZATION AND MAIN LOOP ==="
nl -ba /usr/local/lib/wazuh-collector/collector.py \
  | sed -n '450,570p'

echo
echo "=== RUN FUNCTION: ROTATION AND SHUTDOWN ==="
nl -ba /usr/local/lib/wazuh-collector/collector.py \
  | sed -n '570,710p'

echo
echo "=== MODULE ENTRY POINT ==="
nl -ba /usr/local/lib/wazuh-collector/collector.py \
  | sed -n '700,730p'
