# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 50 — Chapter 1: Restarting the AI Defense Manager
# Section: 1.1 Restart
# Run on: VM 230
# Script 1 of chapter 1 in this part

echo "===== VM230: APPROVED AI DEFENSE MANAGER RESTART ====="

echo
echo "--- Restart service ---"
systemctl restart ai-defense-manager.service
echo "RESTART_EXIT=$?"

echo
echo "--- Active state ---"
systemctl is-active ai-defense-manager.service

echo
echo "--- Service status ---"
systemctl status ai-defense-manager.service --no-pager -l

echo
echo "--- Process metadata ---"
systemctl show ai-defense-manager.service \
  -p MainPID \
  -p ActiveState \
  -p SubState \
  -p User \
  -p WorkingDirectory

echo
echo "--- Local health endpoint ---"
curl --max-time 5 -sS -i http://127.0.0.1:8000/health

echo
echo "NETWORK_CONFIGURATION_CHANGED=NO"
echo "WAZUH_RELAY_REQUEST=NO"
echo "OLLAMA_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
