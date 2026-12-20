# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 10: Adding Monitoring of Grafana (LXC 105) Itself
# Section: 10.2 Checking Reachability from Prometheus
# Run on: LXC 103 lxc-prometheus (root)
# Script 4 of chapter 10 in this part

echo "=== GRAFANA NODE EXPORTER CONNECTIVITY ==="
curl -fsS --max-time 5 http://192.168.0.199:9100/metrics \
  -o /tmp/grafana-node-exporter.metrics

echo "Metric lines:"
wc -l /tmp/grafana-node-exporter.metrics

echo
echo "=== CPU METRIC SAMPLE ==="
grep -m 3 '^node_cpu_seconds_total' \
  /tmp/grafana-node-exporter.metrics
