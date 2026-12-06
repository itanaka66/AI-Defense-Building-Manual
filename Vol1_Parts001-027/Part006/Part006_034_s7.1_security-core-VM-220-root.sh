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
