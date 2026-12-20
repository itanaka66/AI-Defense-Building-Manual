# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 6: Creating the PVE Dashboard
# Section: 6.3 Fixing the File Owner
# Run on: LXC 105 lxc-grafana (root)
# Script 3 of chapter 6 in this part

echo "=== CORRECT DASHBOARD FILE OWNERSHIP ==="
chown grafana:grafana \
  /var/lib/grafana/dashboards \
  /var/lib/grafana/dashboards/pve-overview.json

echo
echo "=== VERIFY OWNERSHIP ==="
stat -c '%U:%G %a %n' \
  /var/lib/grafana/dashboards \
  /var/lib/grafana/dashboards/pve-overview.json

echo
echo "=== VERIFY GRAFANA READ ACCESS ==="
runuser -u grafana -- test -r \
  /var/lib/grafana/dashboards/pve-overview.json \
  && echo "SUCCESS: grafana can read dashboard JSON" \
  || echo "ERROR: grafana cannot read dashboard JSON"
