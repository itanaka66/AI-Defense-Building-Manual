echo "=== RECENT COLLECTOR LOG ==="
journalctl -u wazuh-collector -n 40 --no-pager

echo
echo "=== SERVICE STATUS ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p ExecMainStatus

echo
echo "=== STATE FILE METADATA ==="
stat -c '%U:%G %a %s bytes %y' \
  /var/lib/wazuh-collector/state.json
