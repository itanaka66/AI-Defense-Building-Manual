# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 59 — Chapter 4: Checking Authentication in Production
# Section: 4.2 Order of Authentication
# Run on: VM 230
# Script 3 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== VM230: AUTH ORDER TEST ====="

TOKEN="$(cat /root/ai-defense-client.token)"

echo
echo "--- 1. No token: expected 401 ---"
curl --silent --show-error --max-time 5 \
  -X POST \
  -H 'Content-Type: application/json' \
  --data '{"events":[]}' \
  --output /dev/null \
  --write-out 'NO_TOKEN_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/api/v1/analysis

echo
echo "--- 2. Valid token: expected 422 (schema rejection) ---"
curl --silent --show-error --max-time 5 \
  -X POST \
  -H "Authorization: Bearer ${TOKEN}" \
  -H 'Content-Type: application/json' \
  --data '{"events":[]}' \
  --output /dev/null \
  --write-out 'VALID_TOKEN_INVALID_SCHEMA_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/api/v1/analysis

unset TOKEN

echo
echo "--- 3. Health check ---"
curl --silent --show-error --max-time 5 \
  --output /dev/null \
  --write-out 'HEALTH_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
echo "ANALYSIS_EXECUTION=NO"
echo "PRODUCTION_HISTORY_WRITES=NO"
