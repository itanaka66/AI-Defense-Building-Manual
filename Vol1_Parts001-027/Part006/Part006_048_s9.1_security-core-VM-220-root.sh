echo "=== ALERT FILE LINK RELATIONSHIP ==="
stat -c '%n | inode=%i | links=%h | size=%s | owner=%U:%G | mode=%a' \
  /var/ossec/logs/alerts/alerts.json \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json

echo
echo "=== ALERT DIRECTORY ENTRIES ==="
ls -lai /var/ossec/logs/alerts
ls -lai /var/ossec/logs/alerts/2026/Nov

echo
echo "=== WAZUH MANAGER PROCESSES ==="
ps -eo pid,ppid,user,stat,etime,args \
  | grep -E '[w]azuh-(analysisd|monitord|managerd|logcollector)'

echo
echo "=== WAZUH MANAGER SERVICE ==="
systemctl show wazuh-manager \
  -p ActiveState -p SubState -p MainPID -p NRestarts
