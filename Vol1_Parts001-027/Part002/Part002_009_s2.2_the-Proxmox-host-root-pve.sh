pct exec 109 -- bash -c '
echo "===== WAZUH SERVICE USER ====="
systemctl show wazuh-agent -p User -p Group

echo "===== WAZUH ACCOUNT ====="
getent passwd wazuh || true
id wazuh 2>/dev/null || true

echo "===== AGENT PROCESS ====="
ps -eo user,group,pid,comm | grep -E "wazuh-logcollector|wazuh-agentd" | grep -v grep
'
