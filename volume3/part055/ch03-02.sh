# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 55 — Chapter 3: Access Control and DoS Checks
# Section: 3.2 Documentation and Routes
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== VM230: FASTAPI DOCUMENTATION AND ROUTE AUDIT ====="

./venv/bin/python - <<'PY'
from app.main import app

print("--- FastAPI documentation configuration ---")
print("DOCS_URL =", app.docs_url)
print("REDOC_URL =", app.redoc_url)
print("OPENAPI_URL =", app.openapi_url)

print()
print("--- Registered routes ---")
for route in app.routes:
    methods = sorted(getattr(route, "methods", []) or [])
    path = getattr(route, "path", "<unknown>")
    name = getattr(route, "name", "<unknown>")
    print(f"PATH={path} METHODS={','.join(methods)} NAME={name}")

print()
print("--- OpenAPI security schemes ---")
schema = app.openapi()
components = schema.get("components", {})
print("SECURITY_SCHEMES =", list(components.get("securitySchemes", {}).keys()))
print("GLOBAL_SECURITY =", schema.get("security", []))
PY

echo
echo "--- Listener addresses ---"
ss -lntp | grep -E 'uvicorn|:8000' || true

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "FILES_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
