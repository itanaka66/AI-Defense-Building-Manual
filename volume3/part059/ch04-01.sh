# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 59 — Chapter 4: Checking Authentication in Production
# Section: 4.1 Input Shape of the Analysis API
# Run on: VM 230
# Script 1 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== VM230: LOCAL AUTHENTICATION TEST ====="

echo
echo "--- 1. Analysis endpoint input contract ---"
sed -n '1,120p' app/api/analysis.py

echo
echo "--- 2. Token file metadata ---"
stat -c 'OWNER=%U GROUP=%G MODE=%a SIZE=%s' /root/ai-defense-client.token

echo
echo "--- 3. Local health check ---"
curl --silent --show-error --max-time 5 \
  --output /dev/null \
  --write-out 'HEALTH_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "AUTH_TEST_REQUESTS=NOT_SENT"
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "LIVE_WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
echo "ANALYSIS_EXECUTION=NO"
