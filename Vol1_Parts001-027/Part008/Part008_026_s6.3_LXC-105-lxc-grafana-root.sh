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
