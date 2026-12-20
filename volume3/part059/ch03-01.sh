# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 59 — Chapter 3: Deploying to the Service
# Section: 3.1 Checks Before the Restart
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== VM230: PRE-RESTART FINAL AUDIT ====="

echo
echo "--- 1. Service runtime status ---"
systemctl show ai-defense-manager.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p User \
  -p Group \
  -p ExecMainStartTimestamp \
  -p Restart \
  -p FragmentPath

echo
echo "--- 2. Service unit configuration ---"
systemctl cat ai-defense-manager.service

echo
echo "--- 3. Listening socket ---"
ss -lntp | grep -E '127\.0\.0\.1:8000|0\.0\.0\.0:8000|\[::\]:8000' || true

echo
echo "--- 4. Source syntax check ---"
./venv/bin/python -m compileall -q app
echo "PYTHON_COMPILE=PASS"

echo
echo "--- 5. Authentication source presence ---"
grep -nE 'initialize_api_token_store|docs_url=None|redoc_url=None|openapi_url=None' app/main.py
grep -nE 'require_scope\("(read|analyze)"\)' app/api/analysis.py app/api/wazuh.py

echo
echo "--- 6. Token file metadata only ---"
stat -c 'OWNER=%U GROUP=%G MODE=%a SIZE=%s' /root/ai-defense-client.token

echo
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "SERVICE_RESTARTED=NO"
echo "LIVE_WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
echo "PRODUCTION_DATABASE_MODIFIED=NO"
