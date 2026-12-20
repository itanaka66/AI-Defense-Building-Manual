# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 1: Checking Error Responses
# Section: 1.1 How Error Responses Are Built
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== VM230: API ERROR DISCLOSURE STATIC AUDIT ====="

echo
echo "--- 1. API exception handlers ---"
grep -RInE \
  'except |HTTPException|detail=|raise .*Exception|str\(e\)|repr\(e\)|traceback|logger\.(exception|error)' \
  app/api app/core/api_auth.py app/main.py \
  --include='*.py' |
grep -v '__pycache__' |
head -160

echo
echo "--- 2. Response and middleware configuration ---"
grep -RInE \
  'exception_handler|RequestValidationError|add_middleware|CORSMiddleware|TrustedHostMiddleware|debug=' \
  app \
  --include='*.py' |
grep -v '__pycache__' |
head -120

echo
echo "--- 3. Production service debug settings ---"
systemctl show ai-defense-manager.service \
  -p Environment -p EnvironmentFiles -p ExecStart \
  --no-pager |
sed -E 's/(TOKEN|SECRET|PASSWORD|KEY)=([^ ]+)/\1=[REDACTED]/Ig'

echo
echo "PRODUCTION_DB_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
