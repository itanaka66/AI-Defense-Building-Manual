sleep 5

echo "===== SERVICE STATUS ====="
systemctl is-active wazuh-collector.service

echo
echo "===== PROCESS ====="
systemctl show wazuh-collector.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState

echo
echo "===== COLLECTOR STATE FILE ====="
if test -f /var/lib/wazuh-collector/state.json; then
    stat -c '%U:%G %a %s bytes %n' \
      /var/lib/wazuh-collector/state.json
else
    echo "STATE FILE NOT CREATED"
fi

echo
echo "===== JOURNAL ====="
journalctl -u wazuh-collector.service -n 30 --no-pager
