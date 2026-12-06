echo "=== WAIT FOR AUTO RECOVERY ==="
sleep 15

echo
echo "=== COLLECTOR SERVICE ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p ExecMainStatus

echo
echo "=== RECENT COLLECTOR LOGS ==="
journalctl -u wazuh-collector --since "2 minutes ago" --no-pager \
  | grep -Ei 'started|connection|inserted|duplicate|error|warning' \
  | tail -25
