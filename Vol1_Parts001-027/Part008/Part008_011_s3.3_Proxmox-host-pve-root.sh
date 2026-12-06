echo "=== SERVICE STATUS ==="
systemctl status prometheus-node-exporter.service --no-pager -l

echo
echo "=== LISTEN SOCKET ==="
ss -lntp | grep ':9100'

echo
echo "=== METRICS TEST ==="
curl -fsS http://192.168.0.240:9100/metrics | head -n 15
