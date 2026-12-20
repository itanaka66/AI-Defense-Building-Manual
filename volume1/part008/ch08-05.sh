# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 8: Adding Monitoring of PostgreSQL (LXC 109)
# Section: 8.2 Limiting the Listen Address and Starting
# Run on: LXC 109 postgresql (root)
# Script 5 of chapter 8 in this part

echo "=== SERVICE STATUS ==="
systemctl show prometheus-node-exporter \
  -p ActiveState -p SubState -p MainPID

echo
echo "=== LISTEN ADDRESS ==="
ss -lntp | grep ':9100' || echo "NOT LISTENING"

echo
echo "=== METRICS TEST ==="
curl -fsS --max-time 5 http://192.168.0.151:9100/metrics \
  | grep -m 3 '^node_cpu_seconds_total'
