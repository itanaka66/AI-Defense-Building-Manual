# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 5: Forwarding to VictoriaMetrics (Remote Write)
# Section: 5.3 Applying and Checking the Forwarding
# Run on: LXC 103 lxc-prometheus (root)
# Script 6 of chapter 5 in this part

echo "=== REMOTE WRITE DATA ARRIVAL ==="
curl -fsSG 'http://192.168.0.171:8428/api/v1/query' \
  --data-urlencode 'query=count by (job) ({prometheus_source="lxc-prometheus"})' \
  | python3 -m json.tool

echo
echo "=== REMOTE WRITE ERRORS ==="
journalctl -u prometheus --since "10 minutes ago" --no-pager \
  | grep -Ei 'remote|write|retry|failed|error|dropped' \
  | tail -n 30
