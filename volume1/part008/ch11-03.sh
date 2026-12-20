# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 11: Creating the Integrated Infrastructure Dashboard
# Section: 11.3 Checking That It Loaded
# Run on: LXC 105 lxc-grafana (root)
# Script 3 of chapter 11 in this part

echo "=== WAIT FOR DASHBOARD PROVISIONING ==="
sleep 35

echo
echo "=== PROVISIONING LOGS ==="
journalctl -u grafana-server --since "3 minutes ago" --no-pager \
  | grep -Ei 'provisioning.dashboard|finished to provision|error|infrastructure-overview'

echo
echo "=== GRAFANA HEALTH ==="
curl -fsS http://127.0.0.1:3000/api/health \
  | python3 -m json.tool
