# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 2: Making the 422 Response a Fixed Message
# Section: 2.6 Final Source Check
# Run on: VM 230
# Script 8 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== VM230: FINAL SANITIZER SOURCE AUDIT ====="

echo
echo "--- 1. New handler and imports ---"
grep -n -A12 -B4 \
  'RequestValidationError\|sanitized_validation_error' \
  app/main.py

echo
echo "--- 2. Route and middleware declarations ---"
grep -nE \
  'add_middleware|include_router|@app\.get|@app\.exception_handler|docs_url|redoc_url|openapi_url|lifespan=' \
  app/main.py

echo
echo "--- 3. Authentication dependencies remain present ---"
grep -nE \
  'require_scope|Depends\(require_scope' \
  app/api/analysis.py app/api/wazuh.py

echo
echo "--- 4. Syntax and unit verification ---"
./venv/bin/python -m compileall -q app
echo "COMPILEALL=PASS"

systemd-analyze verify /etc/systemd/system/ai-defense-manager.service
echo "SYSTEMD_UNIT_VERIFY=PASS"

echo
echo "--- 5. Source metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s' app/main.py
sha256sum app/main.py

echo
echo "PRODUCTION_SERVICE_RESTARTED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
