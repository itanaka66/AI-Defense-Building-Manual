# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 1: Connecting Grafana and VictoriaMetrics
# Section: 1.2 Checking That VictoriaMetrics Is Reachable
# Run on: LXC 105 lxc-grafana (root)
# Script 2 of chapter 1 in this part

echo "=== VICTORIAMETRICS VMbr0 HEALTH ==="
curl -sS --max-time 5 \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  http://192.168.0.171:8428/health

echo
echo "=== VICTORIAMETRICS VMbr0 METRICS QUERY ==="
curl -sS --max-time 5 \
  -G 'http://192.168.0.171:8428/api/v1/query' \
  --data-urlencode 'query=up' \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  | head -c 1000
