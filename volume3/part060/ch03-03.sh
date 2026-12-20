# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 3: Final Check of Error Responses
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== VM230: UNHANDLED EXCEPTION CONFIGURATION AUDIT ====="

echo
echo "--- 1. FastAPI application configuration ---"
nl -ba app/main.py | sed -n '80,150p'

echo
echo "--- 2. Uvicorn service command and environment ---"
systemctl cat ai-defense-manager.service

echo
echo "--- 3. Exception handler declarations ---"
grep -RInE \
  '@app\.exception_handler|add_exception_handler|exception_handler\(' \
  app --include='*.py' || true

echo
echo "--- 4. Runtime status ---"
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result \
  --no-pager

echo
echo "READ_ONLY=YES"
echo "PRODUCTION_REQUESTS=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
