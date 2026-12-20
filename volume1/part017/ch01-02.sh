# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 17 — Chapter 1: Aligning File Permissions
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && runuser -u ai-defense -- ./venv/bin/python - <<'PY'
from app.main import app
from app.core.config import settings

print("APP_IMPORT_OK")
print("APP_NAME:", settings.app_name)
print("API_HOST:", settings.api_host)
print("API_PORT:", settings.api_port)
print("OLLAMA_URL:", settings.ollama_base_url)
print("OPENAPI_PATH_COUNT:", len(app.openapi()["paths"]))

for path in sorted(app.openapi()["paths"]):
    print("ROUTE:", path)

print("SERVICE_USER_IMPORT_TEST_OK")
PY
