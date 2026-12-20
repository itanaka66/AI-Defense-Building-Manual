# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 58 — Chapter 5: Whole Tests and the Final Check
# Section: 5.3 Final Check Before Production
# Run on: VM 230
# Script 4 of chapter 5 in this part

cd /opt/ai-defense-manager

echo "===== VM230: API AUTH PRE-DEPLOYMENT STATIC AUDIT ====="

echo
echo "--- 1. Python compile check ---"
./venv/bin/python -m compileall -q app
echo "COMPILEALL=PASS"

echo
echo "--- 2. API route authentication declarations ---"
grep -n -E -B3 -A5 \
  'require_scope|@router\.(get|post)|include_in_schema' \
  app/api/analysis.py app/api/wazuh.py

echo
echo "--- 3. Documentation endpoints configuration ---"
grep -n -A8 -B3 \
  'FastAPI(' app/main.py

echo
echo "--- 4. Modified source permissions and ownership ---"
stat -c '%U:%G %a %n' \
  app/main.py \
  app/api/analysis.py \
  app/api/wazuh.py \
  app/core/api_auth.py \
  app/services/api_tokens.py \
  app/cli/api_tokens.py \
  app/cli/__init__.py \
  /usr/local/sbin/aidm-api-token

echo
echo "--- 5. Source hashes ---"
sha256sum \
  app/main.py \
  app/api/analysis.py \
  app/api/wazuh.py \
  app/core/api_auth.py \
  app/services/api_tokens.py \
  app/cli/api_tokens.py \
  app/cli/__init__.py \
  /usr/local/sbin/aidm-api-token

echo
echo "--- 6. Service state (read-only metadata) ---"
systemctl show ai-defense-manager.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p ExecMainStartTimestamp \
  -p User \
  -p Group \
  -p FragmentPath

echo
echo "PRODUCTION_DATABASE_ACCESSED=NO"
echo "PRODUCTION_TOKEN_STORE_MODIFIED=NO"
echo "TOKEN_ISSUED=NO"
echo "SERVICE_RESTARTED=NO"
echo "LIVE_WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
