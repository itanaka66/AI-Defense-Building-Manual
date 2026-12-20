# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 8: Adding Monitoring of PostgreSQL (LXC 109)
# Section: 8.3 Checking Reachability from Prometheus
# Run on: LXC 103 lxc-prometheus (root)
# Script 6 of chapter 8 in this part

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
