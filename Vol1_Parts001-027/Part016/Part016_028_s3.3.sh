cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from app.main import app

schema = app.openapi()
paths = schema.get("paths", {})

for path in sorted(paths):
    print(path, sorted(paths[path].keys()))

required = {
    ("/health", "get"),
    ("/api/v1/analysis", "post"),
    ("/api/v1/wazuh/events", "get"),
}
actual = {
    (path, method.lower())
    for path, operations in paths.items()
    for method in operations
}
missing = required - actual

if missing:
    raise SystemExit(f"MISSING_OPENAPI_OPERATIONS: {missing}")

print("OPENAPI_ROUTE_REGISTRATION_OK")
PY
