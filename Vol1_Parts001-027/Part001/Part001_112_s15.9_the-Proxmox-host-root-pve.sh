pct exec 105 -- bash -c '
systemctl enable --now wazuh-agent
systemctl status wazuh-agent --no-pager
'
