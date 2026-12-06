echo "=== SERVICE ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "=== LOGS SINCE RESTART ==="
journalctl -u wazuh-collector --since "2026-11-18 23:04:00" --no-pager

echo
echo "=== DATABASE CONNECTION MESSAGES ==="
journalctl -u wazuh-collector --since "2026-11-18 23:04:00" --no-pager \
  | grep -E 'PostgreSQL connection established|ERROR|WARNING|Duplicate alert|Invalid JSON|Alert rejected' \
  || true
