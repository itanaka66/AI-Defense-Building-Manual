# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 9: Adding Monitoring of Prometheus (LXC 103) Itself
# Section: 9.1 Installing and Starting
# Run on: LXC 103 lxc-prometheus (root)
# Script 3 of chapter 9 in this part

echo "=== SERVICE STATUS ==="
systemctl show prometheus-node-exporter \
  -p ActiveState -p SubState -p MainPID

echo
echo "=== LISTEN ADDRESS ==="
ss -lntp | grep ':9100' || echo "NOT LISTENING"

echo
echo "=== METRICS TEST ==="
curl -fsS --max-time 5 http://192.168.0.197:9100/metrics \
  -o /tmp/prometheus-node-exporter.metrics

echo "Metric lines:"
wc -l /tmp/prometheus-node-exporter.metrics

echo
echo "=== CPU METRIC SAMPLE ==="
grep -m 3 '^node_cpu_seconds_total' \
  /tmp/prometheus-node-exporter.metrics
