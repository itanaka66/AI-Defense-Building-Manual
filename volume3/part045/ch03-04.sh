# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 45 — Chapter 3: Repairing the Configuration File
# Section: 3.4 Running Processes and Logs
# Run on: VM 220
# Script 4 of chapter 3 in this part

echo "===== LOGCOLLECTOR PROCESS ====="
ps -eo pid,ppid,stat,comm,args | grep '[w]azuh-logcollector'

echo
echo "===== RECENT WAZUH MANAGER JOURNAL ====="
journalctl -u wazuh-manager --since "2026-11-23 01:00:00 UTC" --no-pager \
  | grep -Ei 'error|warning|invalid|failed|started|logcollector|configuration' \
  | tail -80

echo
echo "===== WAZUH LOG FILE ERRORS ====="
grep -Ei 'error|invalid|failed|warning' \
  /var/ossec/logs/ossec.log 2>/dev/null | tail -60

echo
echo "===== MANAGER SERVICE STATE ====="
systemctl is-active wazuh-manager
