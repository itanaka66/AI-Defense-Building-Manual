# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 10: Adding Monitoring of Grafana (LXC 105) Itself
# Section: 10.4 Checking
# Run on: LXC 103 lxc-prometheus (root)
# Script 9 of chapter 10 in this part

echo "=== VICTORIAMETRICS: GRAFANA TARGET ==="
curl -fsSG 'http://192.168.0.171:8428/api/v1/query' \
  --data-urlencode 'query=up{job="grafana-node",prometheus_source="lxc-prometheus"}' \
  | python3 -m json.tool

echo
echo "=== GRAFANA CPU METRIC COUNT ==="
curl -fsSG 'http://192.168.0.171:8428/api/v1/query' \
  --data-urlencode 'query=count(node_cpu_seconds_total{job="grafana-node"})' \
  | python3 -m json.tool

echo
echo "=== REMOTE WRITE ERRORS ==="
journalctl -u prometheus --since "10 minutes ago" --no-pager \
  | grep -Ei 'remote.?write.*(error|fail)|non-recoverable' \
  || echo "No remote_write errors found"
