echo "=== SERVICE STATUS ==="
systemctl show wazuh-collector \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p NRestarts \
  -p ExecMainStatus

echo
echo "=== RECENT JOURNAL ==="
journalctl -u wazuh-collector -n 30 --no-pager

echo
echo "=== STATE FILE METADATA ==="
stat -c '%n | %U:%G | %a | %s bytes | modified=%y' \
  /var/lib/wazuh-collector/state.json
