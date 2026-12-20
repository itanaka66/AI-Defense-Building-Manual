# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 54 — Chapter 4: Checking Permissions and Restarting
# Section: 4.4 Checking the Startup
# Run on: VM 230
# Script 5 of chapter 4 in this part

echo "===== VM230: POST-RESTART API HEALTH VERIFICATION ====="

echo
echo "--- Listener ---"
ss -lntp | grep '127.0.0.1:8000'

echo
echo "--- Health endpoint ---"
curl --silent --show-error \
  --connect-timeout 3 --max-time 10 \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "API_BINDING=127.0.0.1:8000"
echo "WAZUH_ALERTS_FETCHED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "ANALYSIS_TRIGGERED=NO"
echo "DATABASE_WRITE_TRIGGERED=NO"
