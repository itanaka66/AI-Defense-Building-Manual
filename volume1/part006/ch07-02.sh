# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 7: Deploying the Recursive-Search Version to Production
# Section: 7.1 Checking the Diff and the Caller
# Run on: security-core VM 220 (root)
# Script 2 of chapter 7 in this part

echo "=== open_initial_file ==="
grep -n -A55 -B5 '^def open_initial_file' \
  /tmp/wazuh-collector-rotation-test.py

echo
echo "=== find_inode_file CALL SITES ==="
grep -n -B8 -A12 'find_inode_file(' \
  /tmp/wazuh-collector-rotation-test.py

echo
echo "=== ROTATION SWITCH LOGIC ==="
grep -n -B12 -A35 'ALERT_FILE.stat' \
  /tmp/wazuh-collector-rotation-test.py

echo
echo "=== SERVICE STATUS ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts
