pct exec 103 -- bash -lc '
for metric in \
  wazuh_collector_service_up \
  wazuh_collector_restarts_total \
  wazuh_collector_state_valid \
  wazuh_collector_inode_match \
  wazuh_collector_unread_bytes
do
  echo "===== $metric ====="
  curl -fsS --get http://127.0.0.1:9090/api/v1/query \
    --data-urlencode "query=$metric"
  echo
done
'
