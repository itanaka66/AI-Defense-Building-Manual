echo "=== SERVICE UNIT ==="
systemctl cat prometheus-node-exporter.service

echo
echo "=== DEFAULT CONFIG ==="
if [ -f /etc/default/prometheus-node-exporter ]; then
  cat /etc/default/prometheus-node-exporter
else
  echo "No default config"
fi

echo
echo "=== MASK STATUS ==="
systemctl is-enabled prometheus-node-exporter.service
