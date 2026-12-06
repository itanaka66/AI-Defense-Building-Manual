echo "===== NODE EXPORTER ARGUMENTS ====="
grep -vE '^[[:space:]]*(#|$)' /etc/default/prometheus-node-exporter

echo "===== TEXTFILE COLLECTOR CONFIGURATION ====="
grep -oE -- '--collector.textfile[^ ]*' \
  /etc/default/prometheus-node-exporter

echo "===== WAZUH MANAGER CONTROL STATUS EXIT ====="
/var/ossec/bin/wazuh-control status >/dev/null 2>&1
echo "WAZUH_CONTROL_EXIT=$?"
