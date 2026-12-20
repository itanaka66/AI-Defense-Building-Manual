# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 77 — Chapter 1: Checking the Running API
# Section: 1.2 Whether the Routes Exist
# Run on: VM 230
# Script 2 of chapter 1 in this part

echo "===== LIVE API ROUTE CHECK ====="

curl --silent --show-error --fail \
  --max-time 5 \
  http://127.0.0.1:8000/openapi.json \
  | python3 -c '
import json
import sys

data = json.load(sys.stdin)
paths = data.get("paths", {})

approval_paths = sorted(
    path for path in paths
    if path.startswith("/api/v1/approvals")
)

print("APPROVAL_ROUTE_COUNT=", len(approval_paths))
for path in approval_paths:
    print("LIVE_ROUTE=", path)

print("APPROVAL_ROUTES_LOADED=", "YES" if approval_paths else "NO")
'

echo
echo "===== LIVE ROUTE CHECK COMPLETE ====="
