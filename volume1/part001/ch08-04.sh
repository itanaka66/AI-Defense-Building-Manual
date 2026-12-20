# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 8: Checking Services and Listening Ports
# Section: 8.3 Checking the API and Dashboard Settings
# Run on: security-core VM 220 (root)
# Script 4 of chapter 8 in this part

echo "===== Wazuh API ====="
grep -nE '^[[:space:]]*(host|port):' \
  /var/ossec/api/configuration/api.yaml

echo "===== Wazuh Dashboard ====="
grep -nE '^[[:space:]]*server\.host|^[[:space:]]*server\.port|^[[:space:]]*opensearch\.hosts' \
  /etc/wazuh-dashboard/opensearch_dashboards.yml

echo "===== Firewall ====="
ufw status verbose
