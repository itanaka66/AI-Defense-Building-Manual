# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 55 — Chapter 4: Adding the Limits
# Section: 4.4 Having systemd Load the Settings
# Run on: VM 230
# Script 5 of chapter 4 in this part

echo "===== VM230: DOS PROTECTION SYSTEMD CONFIGURATION LOAD ====="

echo
echo "--- Reload systemd configuration ---"
systemctl daemon-reload
echo "DAEMON_RELOAD_EXIT=$?"

echo
echo "--- Effective service configuration ---"
systemctl cat ai-defense-manager.service

echo
echo "--- Verify unit configuration ---"
systemd-analyze verify ai-defense-manager.service
echo "SYSTEMD_VERIFY_EXIT=$?"

echo
echo "--- Running process ---"
systemctl show ai-defense-manager.service -p MainPID -p ActiveState -p SubState

echo
echo "--- Current listener ---"
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "SERVICE_RESTARTED=NO"
echo "OLLAMA_REQUESTED=NO"
echo "WAZUH_REQUESTED=NO"
echo "DATABASE_WRITES=NO"
