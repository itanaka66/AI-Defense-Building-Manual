# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 8: Deploying to Production and a Startup Problem
# Section: 8.6 Stopping the Automatic Restarts
# Run on: security-core VM 220 (root)
# Script 15 of chapter 8 in this part

echo "=== STARTUP FILE HANDLING ==="
sed -n '300,390p' /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== INODE SEARCH REFERENCES ==="
grep -n -C 4 'find_inode_file\|open_initial_file' \
  /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== ROTATION HANDLING ==="
sed -n '500,680p' /usr/local/lib/wazuh-collector/collector.py
