cd /opt/ai-defense-manager && ./venv/bin/python -m py_compile app/main.py app/api/analysis.py app/api/wazuh.py app/services/analysis_history.py && runuser -u ai-defense -- ./venv/bin/python - <<'PY'
from app.main import app

for route in app.routes:
    methods = getattr(route, "methods", None)
    path = getattr(route, "path", None)
    if path:
        print(",".join(sorted(methods or [])), path)

print("API_IMPORT_CHECK_OK")
PY
