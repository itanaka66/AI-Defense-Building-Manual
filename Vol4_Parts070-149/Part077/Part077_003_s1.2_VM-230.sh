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
