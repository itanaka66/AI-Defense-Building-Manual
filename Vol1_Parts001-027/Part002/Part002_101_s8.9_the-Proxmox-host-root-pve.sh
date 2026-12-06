qm guest exec 220 -- bash -c '
echo "===== WAZUH AGENT STATUS ====="
/var/ossec/bin/agent_control -lc

echo
echo "===== MANAGER RECENT ERRORS ====="
journalctl -u wazuh-manager --since "5 minutes ago" --no-pager \
  | grep -Ei "error|critical|failed" \
  | tail -n 30 || true
'
