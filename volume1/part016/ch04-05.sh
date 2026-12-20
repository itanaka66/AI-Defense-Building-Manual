# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 16 — Chapter 4: The Analysis API
# Section: 4.2 wazuh.py (Analysis Added)
# Run on: ai-defense-manager VM 230 (root)
# Script 5 of chapter 4 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m py_compile app/api/wazuh.py app/schemas/wazuh.py app/services/wazuh_relay.py app/core/config.py && ./venv/bin/python - <<'PY'
from app.main import app

paths = app.openapi()["paths"]

for path in sorted(paths):
    print(path, sorted(paths[path].keys()))

required = {
    ("/health", "get"),
    ("/api/v1/analysis", "post"),
    ("/api/v1/wazuh/events", "get"),
    ("/api/v1/wazuh/analyze", "post"),
}
actual = {
    (path, method.lower())
    for path, operations in paths.items()
    for method in operations
}
missing = required - actual

if missing:
    raise SystemExit(f"MISSING_OPERATIONS: {missing}")

print("WAZUH_INTEGRATION_OPENAPI_OK")
PY
