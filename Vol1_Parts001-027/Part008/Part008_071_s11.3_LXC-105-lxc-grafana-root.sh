echo "=== DASHBOARD PROVISIONING HISTORY ==="
journalctl -u grafana-server \
  --since "2026-11-20 10:20:00" --no-pager \
  | grep -Ei 'provision|dashboard|infrastructure-overview' \
  | tail -60

echo
echo "=== NEW DASHBOARD FILE ==="
stat /var/lib/grafana/dashboards/infrastructure-overview.json
