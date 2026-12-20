# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 4: Adding a Scrape Job to Prometheus
# Section: 4.2 Reloading the Configuration
# Run on: LXC 103 lxc-prometheus (root)
# Script 3 of chapter 4 in this part

echo "=== PROMETHEUS JOBS ==="
curl -fsS 'http://127.0.0.1:9090/api/v1/targets?state=any' \
  | python3 -c '
import json, sys
data = json.load(sys.stdin)
print("API status:", data.get("status"))
for target in data.get("data", {}).get("activeTargets", []):
    print(
        "job:", target.get("labels", {}).get("job"),
        "health:", target.get("health"),
        "url:", target.get("scrapeUrl"),
        "error:", target.get("lastError")
    )
'

echo
echo "=== RECENT PROMETHEUS LOGS ==="
journalctl -u prometheus -n 30 --no-pager
