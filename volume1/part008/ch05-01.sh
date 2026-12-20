# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 5: Forwarding to VictoriaMetrics (Remote Write)
# Section: 5.1 Checking the Current State and Backing Up
# Run on: LXC 103 lxc-prometheus (root)
# Script 1 of chapter 5 in this part

echo "=== REMOTE WRITE CONFIG ==="
grep -n -A 8 -B 2 'remote_write' /etc/prometheus/prometheus.yml \
  || echo "remote_write is not configured"

echo
echo "=== VICTORIAMETRICS CONNECTIVITY ==="
curl -sS --max-time 5 \
  -o /dev/null \
  -w 'HTTP_STATUS=%{http_code}\n' \
  http://192.168.0.171:8428/health
