echo "=== REMOTE WRITE CONFIG ==="
grep -n -A 8 -B 2 'remote_write' /etc/prometheus/prometheus.yml \
  || echo "remote_write is not configured"

echo
echo "=== VICTORIAMETRICS CONNECTIVITY ==="
curl -sS --max-time 5 \
  -o /dev/null \
  -w 'HTTP_STATUS=%{http_code}\n' \
  http://192.168.0.171:8428/health
