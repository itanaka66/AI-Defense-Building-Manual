echo "=== UNIT DEFINITION ==="
systemctl cat prometheus-node-exporter-ipmitool-sensor.service

echo
echo "=== DEPENDENCY RELATIONSHIPS ==="
systemctl show prometheus-node-exporter-ipmitool-sensor.service \
  -p Requires -p Wants -p Requisite \
  -p Before -p After -p PartOf -p WantedBy \
  -p RequiredBy -p ConsistsOf
