echo "=== POSTGRESQL NODE EXPORTER CONNECTIVITY ==="
curl -fsS --max-time 5 http://192.168.0.151:9100/metrics \
  -o /tmp/postgresql-node-exporter.metrics

echo "HTTP metrics: OK"
echo "Metric lines:"
wc -l /tmp/postgresql-node-exporter.metrics

echo
echo "=== CPU METRIC SAMPLE ==="
grep -m 3 '^node_cpu_seconds_total' \
  /tmp/postgresql-node-exporter.metrics
