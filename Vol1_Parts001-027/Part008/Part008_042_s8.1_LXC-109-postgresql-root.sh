echo "=== CURRENT CONFIG ==="
cat /etc/default/prometheus-node-exporter

echo
echo "=== SERVICE MASK ==="
systemctl is-enabled prometheus-node-exporter.service || true
