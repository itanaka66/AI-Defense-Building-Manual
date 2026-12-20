# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 5: Ingesting into Prometheus
# Section: 5.1 Were They Ingested?
# Run on: pve
# Script 1 of chapter 5 in this part

pct exec 103 -- bash -lc '
echo "===== PROMETHEUS TARGET ====="
curl -fsS "http://127.0.0.1:9090/api/v1/query?query=up%7Bjob%3D%22security-core%22%7D"

echo
echo "===== WAZUH MANAGER ====="
curl -fsS "http://127.0.0.1:9090/api/v1/query?query=wazuh_manager_up"

echo
echo "===== WAZUH INDEXER ====="
curl -fsS "http://127.0.0.1:9090/api/v1/query?query=wazuh_indexer_up"

echo
echo "===== WAZUH DASHBOARD ====="
curl -fsS "http://127.0.0.1:9090/api/v1/query?query=wazuh_dashboard_up"

echo
echo "===== WAZUH API ====="
curl -fsS "http://127.0.0.1:9090/api/v1/query?query=wazuh_api_up"
echo
'
