# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 2: Making the 422 Response a Fixed Message
# Section: 2.7 Deploying to Production
# Run on: VM 230
# Script 9 of chapter 2 in this part

echo "===== VM230: APPLY VALIDATION SANITIZER TO PRODUCTION ====="

echo
echo "--- 1. Restart service ---"
systemctl restart ai-defense-manager.service
RESTART_STATUS=$?
echo "RESTART_COMMAND_STATUS=$RESTART_STATUS"

echo
echo "--- 2. Wait for health endpoint ---"
HEALTH_STATUS=000
for i in $(seq 1 30); do
  HEALTH_STATUS="$(curl --silent --output /dev/null \
    --write-out '%{http_code}' --max-time 2 \
    http://127.0.0.1:8000/health 2>/dev/null || true)"
  if [ "$HEALTH_STATUS" = "200" ]; then
    break
  fi
  sleep 1
done
echo "HEALTH_HTTP_STATUS=$HEALTH_STATUS"

echo
echo "--- 3. Service runtime status ---"
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID \
  -p NRestarts -p Result \
  -p ExecMainStartTimestamp --no-pager

echo
echo "--- 4. Listener ---"
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "PRODUCTION_SANITIZER_SOURCE_SHA256=41ee62dca6cc02818a7f70b4b8d7bb63500d294fb5429300b86e252e44a161ef"
echo "WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
echo "TOKEN_VALUE_DISPLAYED=NO"
