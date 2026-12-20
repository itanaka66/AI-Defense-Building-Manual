# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 1: Investigating the Current State
# Section: 1.4 Existing Monitoring Tools
# Run on: VM 220
# Script 7 of chapter 1 in this part

echo "===== NODE EXPORTER ARGUMENTS ====="
grep -vE '^[[:space:]]*(#|$)' /etc/default/prometheus-node-exporter

echo "===== TEXTFILE COLLECTOR CONFIGURATION ====="
grep -oE -- '--collector.textfile[^ ]*' \
  /etc/default/prometheus-node-exporter

echo "===== WAZUH MANAGER CONTROL STATUS EXIT ====="
/var/ossec/bin/wazuh-control status >/dev/null 2>&1
echo "WAZUH_CONTROL_EXIT=$?"
