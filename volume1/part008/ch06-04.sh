# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 6: Creating the PVE Dashboard
# Section: 6.4 Restarting Grafana and Checking
# Run on: LXC 105 lxc-grafana (root)
# Script 4 of chapter 6 in this part

echo "=== RESTART GRAFANA ==="
systemctl restart grafana-server

echo
echo "=== SERVICE STATUS ==="
systemctl is-active grafana-server

echo
echo "=== GRAFANA HEALTH ==="
curl -fsS http://127.0.0.1:3000/api/health \
  | python3 -m json.tool

echo
echo "=== DASHBOARD PROVISIONING LOGS ==="
journalctl -u grafana-server --since "3 minutes ago" --no-pager \
  | grep -Ei 'provision|dashboard|error|failed' \
  | tail -n 30
