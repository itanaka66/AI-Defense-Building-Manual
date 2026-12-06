echo "=== WAZUH SERVICES ==="
systemctl --no-pager --type=service --state=running \
  | grep -i wazuh || true

echo
echo "=== WAZUH RELATED LISTENING PORTS ==="
ss -lntp \
  | grep -E ':(55000|55001|1514|1515|514|9200|9100)\b' \
  || true

echo
echo "=== WAZUH MANAGER STATUS ==="
systemctl show wazuh-manager \
  -p ActiveState -p SubState -p MainPID -p ExecMainStatus

echo
echo "=== COLLECTOR STATUS ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts
