pct exec 103 -- bash -lc '
echo "===== WAZUH MANAGER DAEMON METRICS ====="
curl -fsS -G "http://127.0.0.1:9090/api/v1/query" \
  --data-urlencode "query=wazuh_manager_daemon_up"

echo
echo "===== DAEMON METRIC COUNT ====="
curl -fsS -G "http://127.0.0.1:9090/api/v1/query" \
  --data-urlencode "query=count(wazuh_manager_daemon_up)"
echo
'
