# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 4: Adding a Scrape Job to Prometheus
# Section: 4.2 Reloading the Configuration
# Run on: LXC 103 lxc-prometheus (root)
# Script 2 of chapter 4 in this part

systemctl reload prometheus

echo "=== SERVICE STATUS ==="
systemctl is-active prometheus

echo
echo "=== PVE TARGET STATUS ==="
curl -fsS 'http://127.0.0.1:9090/api/v1/targets?state=active' \
  | python3 -c '
import json, sys
data = json.load(sys.stdin)
for target in data["data"]["activeTargets"]:
    if target["labels"].get("job") == "pve-node":
        print("health:", target["health"])
        print("scrapeUrl:", target["scrapeUrl"])
        print("lastError:", target["lastError"])
'
