echo "=== COLLECTOR RESTART POLICY ==="
systemctl show wazuh-collector \
  -p Restart \
  -p RestartSec \
  -p StartLimitIntervalUSec \
  -p StartLimitBurst \
  -p NRestarts

echo
echo "=== SERVICE UNIT ==="
systemctl cat wazuh-collector
