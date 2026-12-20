# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 56 — Chapter 4: Designing Authentication
# Section: 4.2 The Design Decided
# Run on: VM 230
# Script 2 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== VM230: API AUTHENTICATION DESIGN AUDIT ====="

echo
echo "--- 1. Analysis API ---"
sed -n '1,220p' app/api/analysis.py

echo
echo "--- 2. Wazuh API ---"
sed -n '1,240p' app/api/wazuh.py

echo
echo "--- 3. Application settings (secret values redacted) ---"
sed -n '1,180p' app/core/config.py \
  | sed -E '/token|secret|password|credential|api_key/I s/(=).*/\1[REDACTED]/'

echo
echo "--- 4. Project dependency files ---"
for FILE in pyproject.toml requirements.txt requirements-dev.txt setup.cfg tox.ini pytest.ini; do
    if [ -f "$FILE" ]; then
        echo "[$FILE]"
        grep -niE 'fastapi|starlette|pydantic|httpx|pytest|test|uvicorn|cryptography' "$FILE" \
          | sed -E 's/(token|password|secret|key)[^=]*=.*/\1=[REDACTED]/I'
    fi
done

echo
echo "--- 5. Project root files ---"
find . -maxdepth 2 -type f \
  ! -path './venv/*' \
  ! -path './.git/*' \
  -printf '%p\n' | sort | head -160

echo
echo "--- 6. FastAPI documentation routes ---"
./venv/bin/python - <<'PY'
from app.main import app

for route in app.routes:
    methods = sorted(getattr(route, "methods", []) or [])
    print(
        "PATH=", getattr(route, "path", "[unknown]"),
        "METHODS=", ",".join(methods),
        "NAME=", getattr(route, "name", "[unknown]"),
    )

print("DOCS_URL=", app.docs_url)
print("REDOC_URL=", app.redoc_url)
print("OPENAPI_URL=", app.openapi_url)
PY

echo
echo "--- 7. Test tooling availability ---"
for PACKAGE in pytest pytest_asyncio; do
    ./venv/bin/python -c \
      "import importlib.util; print('$PACKAGE:', 'AVAILABLE' if importlib.util.find_spec('$PACKAGE') else 'NOT_INSTALLED')"
done

echo
echo "--- 8. Service state ---"
systemctl is-active ai-defense-manager.service
ss -lntp '( sport = :8000 )'

echo
echo "SOURCE_FILES_CHANGED=NO"
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "WAZUH_RELAY_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
