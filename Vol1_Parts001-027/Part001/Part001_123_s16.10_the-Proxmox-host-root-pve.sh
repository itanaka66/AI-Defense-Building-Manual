pct exec 109 -- bash -c '
echo "===== WAZUH AGENT INITIAL SCANS ====="
grep -Ei "syscheck|rootcheck|sca|syscollector|evaluation|scan.*(start|end)|scan.*finished" \
  /var/ossec/logs/ossec.log | tail -n 50

echo "===== WARNINGS / ERRORS ====="
grep -Ei "ERROR|WARNING|CRITICAL" \
  /var/ossec/logs/ossec.log | tail -n 20

echo "===== POSTGRESQL SERVICE ====="
systemctl is-active postgresql
'
