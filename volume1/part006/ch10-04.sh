# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 10: Sorting Out the Cause of the Restart Loop
# Section: 10.2 The Structure of Startup Processing
# Run on: security-core VM 220 (root)
# Script 4 of chapter 10 in this part

echo "=== LOAD STATE ==="
nl -ba /usr/local/lib/wazuh-collector/collector.py \
  | sed -n '240,330p'

echo
echo "=== FIND INODE AND OPEN INITIAL FILE ==="
nl -ba /usr/local/lib/wazuh-collector/collector.py \
  | sed -n '310,430p'

echo
echo "=== CURRENT PRODUCTION CODE HASH ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py
