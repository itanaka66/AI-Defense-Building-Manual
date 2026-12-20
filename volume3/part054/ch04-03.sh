# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 54 — Chapter 4: Checking Permissions and Restarting
# Section: 4.3 Restarting
# Run on: VM 230
# Script 3 of chapter 4 in this part

echo "===== VM230: AI DEFENSE MANAGER RESTART ====="

systemctl restart ai-defense-manager.service
echo "RESTART_EXIT_CODE=$?"

echo
echo "--- Service status ---"
systemctl is-active ai-defense-manager.service
systemctl show ai-defense-manager.service \
  -p MainPID -p User -p Group -p ActiveState -p SubState

echo
echo "--- API listener ---"
ss -lntp | grep ':8000' || echo "API_LISTENER_NOT_FOUND"

echo
echo "--- Health check ---"
curl --silent --show-error \
  --connect-timeout 3 --max-time 10 \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "WAZUH_ALERTS_FETCHED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "ANALYSIS_TRIGGERED=NO"
echo "DATABASE_WRITE_TRIGGERED=NO"
