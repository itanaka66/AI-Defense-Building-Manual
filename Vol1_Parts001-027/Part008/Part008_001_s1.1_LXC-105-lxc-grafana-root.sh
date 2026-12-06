echo "=== HOST ==="
hostname
ip -br addr

echo
echo "=== GRAFANA SERVICE ==="
systemctl is-active grafana-server
systemctl status grafana-server --no-pager -l | head -25

echo
echo "=== GRAFANA HTTP ==="
curl -sS --max-time 5 http://127.0.0.1:3000/api/health

echo
echo
echo "=== LISTEN PORT ==="
ss -lntp | grep ':3000' || true

echo
echo "=== GRAFANA PROVISIONING FILES ==="
find /etc/grafana/provisioning -maxdepth 3 -type f \
  -printf '%p\n' 2>/dev/null | sort
