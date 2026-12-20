# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 7: Adding Monitoring of security-core
# Section: 7.5 Applying and Checking
# Run on: LXC 103 lxc-prometheus (root)
# Script 9 of chapter 7 in this part

sleep 20

echo "=== SECURITY CORE TARGET STATUS ==="
curl -fsSG 'http://127.0.0.1:9090/api/v1/targets' \
  --data-urlencode 'state=any' \
  | python3 -c '
import json,sys
data=json.load(sys.stdin)
for target in data["data"]["activeTargets"]:
    if target["labels"].get("job") == "security-core":
        print(json.dumps({
            "job": target["labels"].get("job"),
            "instance": target["labels"].get("instance"),
            "health": target["health"],
            "lastScrape": target["lastScrape"],
            "lastError": target["lastError"]
        }, indent=2))
'

echo
echo "=== SECURITY CORE UP METRIC ==="
curl -fsSG 'http://127.0.0.1:9090/api/v1/query' \
  --data-urlencode 'query=up{job="security-core"}' \
  | python3 -m json.tool
