# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check that the dry-run API is registered in the OpenAPI definition
# Changes: none (checks only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -c '
from app.main import app

paths = [
    path for path in app.openapi()["paths"]
    if "dry-run" in path
]
print("DRY_RUN_OPENAPI_PATHS:", paths)
'
