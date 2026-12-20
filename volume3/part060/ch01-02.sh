# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 1: Checking Error Responses
# Section: 1.2 Middleware and Global Exception Handling
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== VM230: MIDDLEWARE AND GLOBAL ERROR HANDLER AUDIT ====="

echo
echo "--- 1. app/main.py lines 1-150 ---"
nl -ba app/main.py | sed -n '1,150p'

echo
echo "--- 2. Middleware and exception registrations ---"
grep -RInE \
  'add_middleware|@app\.exception_handler|exception_handler\(|ExceptionMiddleware|ServerErrorMiddleware|CORSMiddleware|allow_origins|allow_credentials|allow_methods|allow_headers' \
  app \
  --include='*.py' |
grep -v '__pycache__' |
head -120

echo
echo "--- 3. Debug and reload references ---"
grep -RInE \
  'debug[[:space:]]*=|--reload|reload[[:space:]]*=' \
  app /etc/systemd/system/ai-defense-manager.service \
  --include='*.py' --include='*.service' 2>/dev/null |
head -80

echo
echo "PRODUCTION_DB_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
