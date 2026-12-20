# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 7: Adding Monitoring of security-core
# Section: 7.5 Applying and Checking
# Run on: LXC 103 lxc-prometheus (root)
# Script 10 of chapter 7 in this part

echo "=== SECURITY CORE REMOTE WRITE ARRIVAL ==="
curl -fsSG 'http://192.168.0.171:8428/api/v1/query' \
  --data-urlencode 'query=up{job="security-core",prometheus_source="lxc-prometheus"}' \
  | python3 -m json.tool

echo
echo "=== SECURITY CORE CPU SERIES ==="
curl -fsSG 'http://192.168.0.171:8428/api/v1/query' \
  --data-urlencode 'query=count(node_cpu_seconds_total{job="security-core"})' \
  | python3 -m json.tool

echo
echo "=== REMOTE WRITE ERRORS ==="
journalctl -u prometheus --since "10 minutes ago" --no-pager \
  | grep -Ei 'remote.*error|write.*failed|retrying' \
  | tail -n 20 || true
