# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 1: Connecting Grafana and VictoriaMetrics
# Section: 1.1 Checking Grafana's State
# Run on: LXC 105 lxc-grafana (root)
# Script 1 of chapter 1 in this part

echo "=== HOST ==="
hostname
ip -br addr

echo
echo "=== GRAFANA SERVICE ==="
systemctl is-active grafana-server
systemctl status grafana-server --no-pager -l | head -25

echo
echo "=== GRAFANA HTTP ==="
curl -sS --max-time 5 http://127.0.0.1:3000/api/health

echo
echo
echo "=== LISTEN PORT ==="
ss -lntp | grep ':3000' || true

echo
echo "=== GRAFANA PROVISIONING FILES ==="
find /etc/grafana/provisioning -maxdepth 3 -type f \
  -printf '%p\n' 2>/dev/null | sort
