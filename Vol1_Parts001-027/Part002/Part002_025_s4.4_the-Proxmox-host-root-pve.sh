pct exec 109 -- bash -c '
systemctl restart wazuh-agent

echo "===== SERVICE STATUS ====="
systemctl is-active wazuh-agent

echo
echo "===== RECENT AGENT LOG ====="
journalctl -u wazuh-agent -n 20 --no-pager
'
