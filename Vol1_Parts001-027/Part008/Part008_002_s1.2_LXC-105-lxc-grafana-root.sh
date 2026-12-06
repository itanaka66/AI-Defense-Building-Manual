echo "=== VICTORIAMETRICS VMbr0 HEALTH ==="
curl -sS --max-time 5 \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  http://192.168.0.171:8428/health

echo
echo "=== VICTORIAMETRICS VMbr0 METRICS QUERY ==="
curl -sS --max-time 5 \
  -G 'http://192.168.0.171:8428/api/v1/query' \
  --data-urlencode 'query=up' \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  | head -c 1000
