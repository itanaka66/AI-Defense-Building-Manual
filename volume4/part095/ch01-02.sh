# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 1: Examining the Running API
# Section: 1.1 /openapi.json and /ready
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== FASTAPI APP CONFIG ====="
grep -R -n -E 'FastAPI\(|openapi_url|docs_url|redoc_url|include_router|app\.get\(' \
  app/main.py app/api 2>/dev/null | head -100

echo
echo "===== LOCAL ROOT RESPONSE ====="
curl -sS -i --max-time 5 http://127.0.0.1:8000/ | head -20

echo
echo "===== API ROUTE DECLARATIONS ====="
grep -R -n -E '@router\.(get|post)|@app\.(get|post)' \
  app/api | head -100
