# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 9: Adding Monitoring of Prometheus (LXC 103) Itself
# Section: 9.3 Checking
# Run on: LXC 103 lxc-prometheus (root)
# Script 8 of chapter 9 in this part

echo "=== VICTORIAMETRICS PROMETHEUS TARGET ==="
curl -fsSG 'http://192.168.0.171:8428/api/v1/query' \
  --data-urlencode 'query=up{job="prometheus-node",prometheus_source="lxc-prometheus"}' \
  | python3 -m json.tool

echo
echo "=== CPU METRIC COUNT ==="
curl -fsSG 'http://192.168.0.171:8428/api/v1/query' \
  --data-urlencode 'query=count(node_cpu_seconds_total{job="prometheus-node"})' \
  | python3 -m json.tool

echo
echo "=== REMOTE WRITE ERRORS ==="
journalctl -u prometheus --since "10 minutes ago" --no-pager \
  | grep -Ei 'remote.?write.*(error|fail)|non-recoverable' \
  || echo "NO REMOTE WRITE ERRORS FOUND"
