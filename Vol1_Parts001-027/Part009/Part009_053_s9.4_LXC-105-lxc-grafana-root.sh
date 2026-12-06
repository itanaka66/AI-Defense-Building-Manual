echo "=== SERVICE STATE ==="
systemctl show prometheus-node-exporter-ipmitool-sensor.service \
  -p LoadState \
  -p ActiveState \
  -p SubState \
  -p Result \
  -p ExecMainCode \
  -p ExecMainStatus \
  -p NRestarts

echo
echo "=== RECENT SERVICE LOGS ==="
journalctl -u prometheus-node-exporter-ipmitool-sensor.service \
  --since "30 minutes ago" \
  --no-pager -n 30 -o short-iso
