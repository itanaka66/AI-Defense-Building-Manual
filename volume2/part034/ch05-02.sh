# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 5: Ingesting into Prometheus
# Section: 5.1 Were They Ingested?
# Run on: pve
# Script 2 of chapter 5 in this part

pct exec 103 -- bash -lc '
echo "===== WAZUH MANAGER DAEMON METRICS ====="
curl -fsS -G "http://127.0.0.1:9090/api/v1/query" \
  --data-urlencode "query=wazuh_manager_daemon_up"

echo
echo "===== DAEMON METRIC COUNT ====="
curl -fsS -G "http://127.0.0.1:9090/api/v1/query" \
  --data-urlencode "query=count(wazuh_manager_daemon_up)"
echo
'
