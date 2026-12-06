pct exec 109 -- bash -c '
echo "===== WAZUH AGENT STATUS ====="
systemctl status wazuh-agent --no-pager -l

echo "===== WAZUH PROCESSES ====="
pgrep -a -f "wazuh|ossec" || true

echo "===== WAZUH GROUP MEMBERSHIP ====="
getent group wazuh
'
