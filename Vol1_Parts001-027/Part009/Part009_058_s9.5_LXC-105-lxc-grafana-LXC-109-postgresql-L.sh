echo "=== IPMI TIMER ==="
systemctl show prometheus-node-exporter-ipmitool-sensor.timer \
  -p LoadState -p ActiveState -p UnitFileState

echo
echo "=== NODE EXPORTER ==="
systemctl show prometheus-node-exporter.service \
  -p LoadState -p ActiveState -p SubState -p MainPID
