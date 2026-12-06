echo "=== TIMER DEFINITION ==="
systemctl cat prometheus-node-exporter-ipmitool-sensor.timer

echo
echo "=== TIMER STATE ==="
systemctl show prometheus-node-exporter-ipmitool-sensor.timer \
  -p LoadState -p ActiveState -p SubState \
  -p Triggers -p TriggeredBy -p OnCalendar -p OnUnitActiveSec

echo
echo "=== NODE EXPORTER STATE ==="
systemctl show prometheus-node-exporter.service \
  -p LoadState -p ActiveState -p SubState -p MainPID
