# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 4: Monitoring Settings for the Wazuh Agent
# Section: 4.5 Confirming That Monitoring Has Started
# Run on: the Proxmox host (root@pve)
# Script 5 of chapter 4 in this part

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
