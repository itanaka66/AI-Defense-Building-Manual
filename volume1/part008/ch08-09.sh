# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 8: Adding Monitoring of PostgreSQL (LXC 109)
# Section: 8.5 Checking
# Run on: LXC 103 lxc-prometheus (root)
# Script 9 of chapter 8 in this part

echo "=== POSTGRESQL TARGET STATUS ==="
curl -fsSG 'http://127.0.0.1:9090/api/v1/targets' \
  --data-urlencode 'state=active' \
  | python3 -c '
import json,sys
data=json.load(sys.stdin)
for t in data["data"]["activeTargets"]:
    if t["labels"].get("job") == "postgresql-node":
        print(json.dumps({
            "health": t["health"],
            "scrapeUrl": t["scrapeUrl"],
            "lastError": t["lastError"],
            "labels": t["labels"]
        }, indent=2))
'

echo
echo "=== PROMETHEUS UP QUERY ==="
curl -fsSG 'http://127.0.0.1:9090/api/v1/query' \
  --data-urlencode 'query=up{job="postgresql-node"}' \
  | python3 -m json.tool
