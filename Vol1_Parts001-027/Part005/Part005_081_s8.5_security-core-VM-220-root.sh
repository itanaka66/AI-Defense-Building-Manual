echo "=== SYSTEMD STATUS ==="
systemctl status wazuh-collector --no-pager -l

echo
echo "=== SERVICE PROPERTIES ==="
systemctl show wazuh-collector \
  -p ActiveState \
  -p SubState \
  -p Result \
  -p MainPID \
  -p NRestarts \
  -p ExecMainStatus

echo
echo "=== RECENT JOURNAL ==="
journalctl -u wazuh-collector -n 60 --no-pager -o short-iso
