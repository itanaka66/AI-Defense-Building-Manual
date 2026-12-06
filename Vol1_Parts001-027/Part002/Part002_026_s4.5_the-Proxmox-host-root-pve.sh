pct exec 109 -- bash -c '
echo "===== LOGCOLLECTOR PROCESS ====="
pgrep -af wazuh-logcollector

echo
echo "===== POSTGRESQL LOG MONITOR REFERENCES ====="
grep -Ei "postgresql-wazuh/events.log|events.log" /var/ossec/logs/ossec.log | tail -n 20

echo
echo "===== FILTER OUTPUT PERMISSIONS ====="
stat -c "%U:%G %a %n" /var/log/postgresql-wazuh/events.log

echo
echo "===== WAZUH USER READ TEST ====="
runuser -u wazuh -- test -r /var/log/postgresql-wazuh/events.log \
  && echo "PASS: wazuh can read sanitized events"
'
