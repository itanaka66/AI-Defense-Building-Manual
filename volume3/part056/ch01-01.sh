# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 56 — Chapter 1: API Authentication and Paths to the API
# Section: 1.1 Authentication and Authorization
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== VM230: API AUTHENTICATION AND AUTHORIZATION AUDIT ====="

echo
echo "--- 1. API route files ---"
find app/api -maxdepth 3 -type f -name '*.py' -print | sort

echo
echo "--- 2. Analysis API ---"
if [ -f app/api/analysis.py ]; then
    nl -ba app/api/analysis.py
fi

echo
echo "--- 3. Wazuh API ---"
if [ -f app/api/wazuh.py ]; then
    nl -ba app/api/wazuh.py
fi

echo
echo "--- 4. Main application and middleware ---"
nl -ba app/main.py

echo
echo "--- 5. Authentication and authorization references ---"
grep -RInE \
'AuthenticationMiddleware|BaseHTTPMiddleware|HTTPBearer|HTTPBasic|OAuth2|APIKey|Depends\(|Security\(|authenticate|authorize|permission|current_user|CORS|allow_origins' \
app --include='*.py' \
| grep -vE '(__pycache__|test_)' || true

echo
echo "--- 6. Route declarations ---"
grep -RInE \
'@router\.(get|post|put|delete|patch)|@app\.(get|post|put|delete|patch)' \
app --include='*.py' || true

echo
echo "--- 7. OpenAPI security declaration ---"
./venv/bin/python - <<'PY'
from app.main import app

schema = app.openapi()
print("GLOBAL_SECURITY =", schema.get("security", []))
print("SECURITY_SCHEMES =", schema.get("components", {}).get("securitySchemes", {}))

for path, methods in sorted(schema.get("paths", {}).items()):
    for method, operation in sorted(methods.items()):
        if method.lower() in {"get", "post", "put", "patch", "delete"}:
            print(
                method.upper(),
                path,
                "SECURITY =", operation.get("security", "<not declared>")
            )
PY

echo
echo "--- 8. Runtime exposure ---"
ss -lntp | grep ':8000' || true
systemctl is-active ai-defense-manager.service

echo
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
echo "OLLAMA_REQUESTED=NO"
echo "WAZUH_REQUESTED=NO"
echo "DATABASE_WRITES=NO"
