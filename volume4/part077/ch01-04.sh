# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 77 — Chapter 1: Checking the Running API
# Section: 1.2 Whether the Routes Exist
# Run on: VM 230
# Script 4 of chapter 1 in this part

echo "===== LIVE APPROVAL ROUTE PROBE ====="

for action in approve reject; do
    echo
    echo "--- POST /api/v1/approvals/00000000-0000-4000-8000-000000000001/$action ---"

    curl --silent --show-error \
      --max-time 5 \
      --output /dev/null \
      --write-out 'HTTP_STATUS=%{http_code}\n' \
      --request POST \
      "http://127.0.0.1:8000/api/v1/approvals/00000000-0000-4000-8000-000000000001/$action"
done

echo
echo "===== HEALTH CHECK ====="
curl --silent --show-error --max-time 5 \
  --write-out '\nHTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "LIVE_APPROVAL_ROUTE_PROBE_COMPLETE"
