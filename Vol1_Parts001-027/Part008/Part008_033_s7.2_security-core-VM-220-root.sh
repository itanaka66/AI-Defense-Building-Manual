echo "=== REMOVE RUNTIME MASK ==="
systemctl unmask --runtime prometheus-node-exporter.service

echo
echo "=== VERIFY UNMASK ==="
systemctl is-enabled prometheus-node-exporter.service

echo
echo "=== ENABLE AND START ==="
systemctl enable --now prometheus-node-exporter.service

echo
echo "=== SERVICE STATUS ==="
systemctl is-active prometheus-node-exporter.service

echo
echo "=== LISTEN ADDRESS ==="
ss -lntp | grep ':9100'
