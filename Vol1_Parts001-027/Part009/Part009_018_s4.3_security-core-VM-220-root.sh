echo "=== COLLECTOR SERVICE ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p ExecMainStatus

echo
echo "=== COLLECTOR LOGS (LAST 10 MINUTES) ==="
journalctl -u wazuh-collector --since "10 minutes ago" --no-pager \
  | tail -100

echo
echo "=== RECENT ERRORS ==="
journalctl -u wazuh-collector --since "10 minutes ago" --no-pager \
  | grep -iE 'error|exception|traceback|failed|critical|permission denied' \
  | tail -50 || true
