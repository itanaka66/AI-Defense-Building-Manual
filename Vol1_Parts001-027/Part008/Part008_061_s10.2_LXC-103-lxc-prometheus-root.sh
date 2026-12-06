echo "=== GRAFANA NODE EXPORTER CONNECTIVITY ==="
curl -fsS --max-time 5 http://192.168.0.199:9100/metrics \
  -o /tmp/grafana-node-exporter.metrics

echo "Metric lines:"
wc -l /tmp/grafana-node-exporter.metrics

echo
echo "=== CPU METRIC SAMPLE ==="
grep -m 3 '^node_cpu_seconds_total' \
  /tmp/grafana-node-exporter.metrics
