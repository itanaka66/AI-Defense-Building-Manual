# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 11: Creating the Integrated Infrastructure Dashboard
# Section: 11.3 Checking That It Loaded
# Run on: LXC 105 lxc-grafana (root)
# Script 4 of chapter 11 in this part

echo "=== DASHBOARD PROVISIONING HISTORY ==="
journalctl -u grafana-server \
  --since "2026-11-20 10:20:00" --no-pager \
  | grep -Ei 'provision|dashboard|infrastructure-overview' \
  | tail -60

echo
echo "=== NEW DASHBOARD FILE ==="
stat /var/lib/grafana/dashboards/infrastructure-overview.json
