# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 9: Checking and Fixing the DB Insert
# Section: 9.4 Backing Up Before the Fix
# Run on: security-core VM 220 (root)
# Script 5 of chapter 9 in this part

sed -n '38,78p' /usr/local/lib/wazuh-collector/collector.py

echo
echo "===== process_line ====="

sed -n '280,310p' /usr/local/lib/wazuh-collector/collector.py
