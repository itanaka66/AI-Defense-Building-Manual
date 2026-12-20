# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 10: Adding Monitoring of Grafana (LXC 105) Itself
# Section: 10.4 Checking
# Run on: LXC 103 lxc-prometheus (root)
# Script 8 of chapter 10 in this part

echo "=== GRAFANA TARGET STATUS ==="
curl -fsSG 'http://127.0.0.1:9090/api/v1/targets' \
  --data-urlencode 'state=active' \
  | python3 -c '
import json, sys
data = json.load(sys.stdin)
for target in data["data"]["activeTargets"]:
    if target["labels"].get("job") == "grafana-node":
        print("health:", target["health"])
        print("scrapeUrl:", target["scrapeUrl"])
        print("lastError:", target["lastError"])
        print("lastScrape:", target["lastScrape"])
'

echo
echo "=== PROMETHEUS UP QUERY ==="
curl -fsSG 'http://127.0.0.1:9090/api/v1/query' \
  --data-urlencode 'query=up{job="grafana-node"}' \
  | python3 -m json.tool
