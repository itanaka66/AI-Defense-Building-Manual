echo "=== PVE NODE EXPORTER CONNECTIVITY ==="
curl -fsS --max-time 5 \
  http://192.168.0.240:9100/metrics \
  -o /tmp/pve-node-metrics.prom \
  && grep -E '^(node_uname_info|node_cpu_seconds_total|node_memory_MemTotal_bytes)' \
     /tmp/pve-node-metrics.prom | head -n 10

echo
echo "=== HTTP RESULT ==="
test -s /tmp/pve-node-metrics.prom && echo "SUCCESS: metrics received"
