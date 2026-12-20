# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 45 — Chapter 3: Repairing the Configuration File
# Section: 3.4 Running Processes and Logs
# Run on: VM 220
# Script 5 of chapter 3 in this part

echo "===== WAZUH PROCESS HEALTH ====="
ps -eo pid,stat,%cpu,%mem,comm | grep -E 'wazuh-(analysisd|remoted|logcollector|db|modulesd|syscheckd)'

echo
echo "===== WAZUH INTERNAL QUEUE STATUS ====="
if [ -x /var/ossec/bin/wazuh-control ]; then
    /var/ossec/bin/wazuh-control status
fi

echo
echo "===== WAZUH ALERT FILE METADATA ====="
stat -c 'FILE=%n SIZE=%s OWNER=%U:%G MODE=%a MTIME=%y' \
  /var/ossec/logs/alerts/alerts.json \
  /var/ossec/logs/alerts/alerts.log 2>/dev/null

echo
echo "===== WAZUH MANAGER STATE ====="
systemctl is-active wazuh-manager
