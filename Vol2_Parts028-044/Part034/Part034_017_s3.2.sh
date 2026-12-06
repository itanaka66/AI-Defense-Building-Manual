systemctl stop wazuh-platform-metrics.timer

echo "===== TIMER STATE ====="
systemctl is-active wazuh-platform-metrics.timer

echo "===== METRICS SERVICE STATE ====="
systemctl show wazuh-platform-metrics.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus

echo "===== REMAINING PROCESSES ====="
ps -eo pid,ppid,stat,etime,args | grep -E '[w]azuh-platform-metrics|[w]azuh-control'
