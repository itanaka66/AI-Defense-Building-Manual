# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 3: Failing When Run by the Timer
# Section: 3.3 Investigating the Cause
# Run on: VM 220
# Script 5 of chapter 3 in this part

echo "===== STATUS IMPLEMENTATION ====="
grep -n -A100 -B20 'status)' /var/ossec/bin/wazuh-control | head -140

echo "===== STATUS RELATED FUNCTIONS ====="
grep -n -E 'status|is_running|pid|timeout|sleep' \
  /var/ossec/bin/wazuh-control | head -100

echo "===== MANAGER PROCESS DETAILS ====="
ps -eo pid,ppid,stat,wchan:24,etime,comm | grep -E 'wazuh|PID'
