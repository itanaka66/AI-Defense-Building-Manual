# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 59 — Chapter 3: Deploying to the Service
# Section: 3.2 Restart
# Run on: VM 230
# Script 2 of chapter 3 in this part

echo "===== VM230: APPROVED API SERVICE RESTART ====="

systemctl restart ai-defense-manager.service

echo
echo "===== SERVICE STATUS ====="
systemctl show ai-defense-manager.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p ExecMainStartTimestamp

echo
echo "===== LISTENING SOCKET ====="
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "===== LOCAL HEALTH CHECK ====="
curl --silent --show-error \
  --max-time 5 \
  --output /dev/null \
  --write-out 'HTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "LIVE_WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
