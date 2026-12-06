echo "=== VICTORIAMETRICS POSTGRESQL TARGET ==="
curl -fsSG 'http://192.168.0.171:8428/api/v1/query' \
  --data-urlencode 'query=up{job="postgresql-node",prometheus_source="lxc-prometheus"}' \
  | python3 -m json.tool

echo
echo "=== POSTGRESQL CPU METRIC COUNT ==="
curl -fsSG 'http://192.168.0.171:8428/api/v1/query' \
  --data-urlencode 'query=count(node_cpu_seconds_total{job="postgresql-node"})' \
  | python3 -m json.tool

echo
echo "=== REMOTE WRITE ERRORS ==="
journalctl -u prometheus --since "10 minutes ago" --no-pager \
  | grep -Ei 'remote.?write.*(error|fail)|non-recoverable' \
  || echo "NO REMOTE WRITE ERRORS FOUND"
