# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 7: Adding Monitoring of security-core
# Section: 7.3 Checking Reachability from Prometheus
# Run on: LXC 103 lxc-prometheus (root)
# Script 6 of chapter 7 in this part

echo "=== SECURITY CORE NODE EXPORTER CONNECTIVITY ==="
curl -fsS --max-time 5 \
  http://192.168.0.220:9100/metrics \
  -o /tmp/security-core-node-metrics.prom \
  && echo "SUCCESS: metrics received"

echo
echo "=== METRIC SAMPLE ==="
grep -m 5 '^node_cpu_seconds_total' \
  /tmp/security-core-node-metrics.prom

echo
echo "=== METRIC COUNTS ==="
wc -l /tmp/security-core-node-metrics.prom
