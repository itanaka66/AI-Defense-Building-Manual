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
