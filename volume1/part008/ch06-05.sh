# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 6: Creating the PVE Dashboard
# Section: 6.4 Restarting Grafana and Checking
# Run on: LXC 105 lxc-grafana (root)
# Script 5 of chapter 6 in this part

echo "=== GRAFANA HEALTH ==="
curl -fsS http://127.0.0.1:3000/api/health \
  | python3 -m json.tool

echo
echo "=== DASHBOARD PROVISIONING RESULT ==="
journalctl -u grafana-server --since "5 minutes ago" --no-pager \
  | grep -Ei 'pve|provisioning.dashboard|finished to provision|error' \
  | tail -n 30

echo
echo "=== DASHBOARD FILE ACCESS ==="
runuser -u grafana -- test -r \
  /var/lib/grafana/dashboards/pve-overview.json \
  && echo "SUCCESS"
