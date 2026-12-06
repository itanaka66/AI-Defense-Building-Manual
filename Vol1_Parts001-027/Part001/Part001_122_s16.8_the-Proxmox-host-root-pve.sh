pct exec 109 -- bash -c '
set -e
systemctl enable --now wazuh-agent

echo "===== SERVICE STATUS ====="
systemctl status wazuh-agent --no-pager -l
'
