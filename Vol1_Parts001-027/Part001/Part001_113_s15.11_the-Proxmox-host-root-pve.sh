pct exec 105 -- bash -c '
echo "===== WAZUH AGENT MEMORY ====="
ps -o pid,rss,comm -C wazuh-agentd,wazuh-syscheckd,wazuh-logcollector,wazuh-modulesd

echo "===== AGENT LOG ====="
tail -n 30 /var/ossec/logs/ossec.log

echo "===== GRAFANA STATUS ====="
systemctl is-active grafana-server
'
