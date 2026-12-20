# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 77 — Chapter 1: Checking the Running API
# Section: 1.2 Whether the Routes Exist
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. FASTAPI APPLICATION CONFIGURATION ====="
sed -n '70,145p' app/main.py

echo
echo "===== 2. OPENAPI AND DOCS CONFIGURATION ====="
grep -R -n --exclude-dir=venv --exclude='*.pyc' \
  -E 'FastAPI\(|openapi_url|docs_url|redoc_url|include_in_schema' \
  app

echo
echo "===== 3. ROUTER PREFIXES ====="
grep -R -n --exclude-dir=venv --exclude='*.pyc' \
  -E 'APIRouter\(.*prefix|@router\.(get|post|put|delete)' \
  app/api

echo
echo "FASTAPI_ROUTE_CONFIGURATION_INSPECTION_COMPLETE"
