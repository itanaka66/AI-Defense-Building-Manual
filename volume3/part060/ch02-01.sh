# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 2: Making the 422 Response a Fixed Message
# Section: 2.1 Checking the Impact
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== VM230: VALIDATION ERROR CLIENT COMPATIBILITY AUDIT ====="

echo
echo "--- 1. FastAPI / Pydantic versions ---"
./venv/bin/python - <<'PY'
import fastapi
import pydantic
print("FASTAPI_VERSION=", fastapi.__version__)
print("PYDANTIC_VERSION=", pydantic.__version__)
PY

echo
echo "--- 2. Validation error response references ---"
grep -RInE \
  'RequestValidationError|422|Unprocessable Entity|response\.json\(\).*detail|detail.*response|loc.*msg.*type' \
  app tests 2>/dev/null |
head -160

echo
echo "--- 3. API request models ---"
grep -RInE \
  '^class .*Request|^class .*Model|model_config|Field\(' \
  app/api app/models \
  --include='*.py' 2>/dev/null |
head -160

echo
echo "SOURCE_MODIFIED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
