VM='http://192.168.0.171:8428'

for QUERY in \
  'node_load1{job=~"pve-node|security-core|postgresql-node|prometheus-node|grafana-node"}' \
  'node_memory_MemAvailable_bytes{job=~"pve-node|security-core|postgresql-node|prometheus-node|grafana-node"}' \
  'node_filesystem_avail_bytes{job=~"pve-node|security-core|postgresql-node|prometheus-node|grafana-node",mountpoint="/"}'
do
  echo
  echo "=== $QUERY ==="
  curl -sS --max-time 10 -G "$VM/api/v1/query" \
    --data-urlencode "query=$QUERY"
  echo
done
