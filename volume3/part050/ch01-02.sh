# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 50 — Chapter 1: Restarting the AI Defense Manager
# Section: 1.2 Checking the Startup
# Run on: VM 230
# Script 2 of chapter 1 in this part

echo "===== VM230: POST-RESTART API HEALTH VERIFICATION ====="

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "--- Listener port 8000 ---"
ss -lntp '( sport = :8000 )'

echo
echo "--- Health endpoint retry ---"
for i in 1 2 3 4 5; do
  echo "ATTEMPT=$i"
  curl --max-time 3 -sS -i http://127.0.0.1:8000/health
  CURL_STATUS=$?
  echo "CURL_EXIT=$CURL_STATUS"
  if [ "$CURL_STATUS" -eq 0 ]; then
    break
  fi
  sleep 2
done

echo
echo "--- Recent service logs ---"
journalctl -u ai-defense-manager.service -n 40 --no-pager

echo
echo "--- Process metadata ---"
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState

echo
echo "WAZUH_RELAY_REQUEST=NO"
echo "OLLAMA_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
