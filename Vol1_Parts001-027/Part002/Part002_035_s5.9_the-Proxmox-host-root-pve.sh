echo "===== POSTGRESQL AGENT LOG ====="
pct exec 109 -- bash -c '
tail -n 35 /var/ossec/logs/ossec.log
'

echo
echo "===== MANAGER AGENT STATUS ====="
qm guest exec 220 -- /var/ossec/bin/agent_control -lc
