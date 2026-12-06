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
