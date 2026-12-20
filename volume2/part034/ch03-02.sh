# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 3: Failing When Run by the Timer
# Section: 3.1 Finding the Failure
# Run on: VM 220
# Script 2 of chapter 3 in this part

echo "===== PLATFORM METRICS PROCESSES ====="
ps -eo pid,ppid,stat,etime,args | grep -E '[w]azuh-platform-metrics|[w]azuh-control|[w]azuh-control status'

echo "===== WAZUH MANAGER SERVICE ====="
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p MainPID -p Result

echo "===== MANAGER PROCESS SUMMARY ====="
ps -eo stat,comm | grep -E 'wazuh|PID' | head -40
