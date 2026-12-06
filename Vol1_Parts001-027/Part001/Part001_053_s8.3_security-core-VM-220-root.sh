echo "===== Wazuh API ====="
grep -nE '^[[:space:]]*(host|port):' \
  /var/ossec/api/configuration/api.yaml

echo "===== Wazuh Dashboard ====="
grep -nE '^[[:space:]]*server\.host|^[[:space:]]*server\.port|^[[:space:]]*opensearch\.hosts' \
  /etc/wazuh-dashboard/opensearch_dashboards.yml

echo "===== Firewall ====="
ufw status verbose
