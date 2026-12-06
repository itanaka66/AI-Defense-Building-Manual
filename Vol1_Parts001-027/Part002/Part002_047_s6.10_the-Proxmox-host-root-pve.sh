qm guest exec 220 -- bash -c '
echo "===== WAZUH AGENTS ====="
/var/ossec/bin/agent_control -lc

echo
echo "===== MANAGER ERRORS ====="
journalctl -u wazuh-manager --since "2026-11-18 06:32:20" --no-pager \
  | grep -Ei "error|critical|failed|started|running" \
  | tail -n 30
'
