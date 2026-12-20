# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 5: Checking That the SOC Platform Is Running
# Section: 5.1 VictoriaMetrics and Metrics
# Run on: security-core VM 220 (root)
# Script 1 of chapter 5 in this part

echo "=== VICTORIAMETRICS HEALTH ==="
curl -sS --max-time 5 -w '\nHTTP_STATUS=%{http_code}\n' \
  http://192.168.0.171:8428/health

echo
echo "=== PROMETHEUS METRICS QUERY ==="
curl -sS --max-time 10 -G \
  'http://192.168.0.171:8428/api/v1/query' \
  --data-urlencode 'query=up' \
  -w '\nHTTP_STATUS=%{http_code}\n'
