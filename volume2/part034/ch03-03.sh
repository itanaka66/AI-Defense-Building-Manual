# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 3: Failing When Run by the Timer
# Section: 3.2 Stopping Only the Monitoring Service
# Run on: VM 220
# Script 3 of chapter 3 in this part

systemctl stop wazuh-platform-metrics.timer

echo "===== TIMER STATE ====="
systemctl is-active wazuh-platform-metrics.timer

echo "===== METRICS SERVICE STATE ====="
systemctl show wazuh-platform-metrics.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus

echo "===== REMAINING PROCESSES ====="
ps -eo pid,ppid,stat,etime,args | grep -E '[w]azuh-platform-metrics|[w]azuh-control'
