# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 3: Checks Before Putting It into Production
# Section: 3.2 Files Changed After Startup
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== LIVE HEALTH ====="
curl -sS -i --max-time 5 http://127.0.0.1:8000/health \
  | head -12

echo
echo "===== LIVE READINESS ====="
curl -sS -i --max-time 5 http://127.0.0.1:8000/ready \
  | head -12

echo
echo "===== LIVE ANALYSIS ROUTES ====="
curl -sS -i --max-time 5 http://127.0.0.1:8000/openapi.json \
  | head -8

echo
echo "===== DISK ROUTE DEFINITIONS ====="
grep -n -E '@app\.(get|post)|include_router|docs_url|openapi_url' \
  app/main.py app/api/analysis.py app/api/wazuh.py
