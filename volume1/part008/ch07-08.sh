# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 7: Adding Monitoring of security-core
# Section: 7.5 Applying and Checking
# Run on: LXC 103 lxc-prometheus (root)
# Script 8 of chapter 7 in this part

echo "=== RELOAD PROMETHEUS ==="
systemctl reload prometheus

echo
echo "=== SERVICE STATUS ==="
systemctl is-active prometheus

echo
echo "=== SECURITY CORE TARGET ==="
sleep 3
curl -fsSG 'http://127.0.0.1:9090/api/v1/targets' \
  --data-urlencode 'state=any' \
  | python3 -c '
import json,sys
data=json.load(sys.stdin)
for group in data["data"]["activeTargets"]:
    if group["labels"].get("job") == "security-core":
        print(json.dumps({
            "job": group["labels"].get("job"),
            "instance": group["labels"].get("instance"),
            "health": group["health"],
            "lastError": group["lastError"]
        }, indent=2))
'
