echo "=== LOGS AFTER RECOVERY ==="
journalctl -u wazuh-collector \
  --since "2026-11-20 04:44:17" \
  --no-pager

echo
echo "=== ERRORS AFTER RECOVERY ==="
journalctl -u wazuh-collector \
  --since "2026-11-20 04:44:17" \
  --no-pager \
  | grep -iE 'error|exception|traceback|failed|critical|permission denied' \
  || echo "No errors after recovery"

echo
echo "=== CURRENT SERVICE ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts
