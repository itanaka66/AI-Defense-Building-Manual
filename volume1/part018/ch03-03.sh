# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 3: Building It into the API
# Section: 3.2 Checking the Syntax and Routes
# Run on: ai-defense-manager VM 230 (root)
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m py_compile app/main.py app/api/analysis.py app/api/wazuh.py app/services/analysis_history.py && runuser -u ai-defense -- ./venv/bin/python - <<'PY'
from app.main import app

for route in app.routes:
    methods = getattr(route, "methods", None)
    path = getattr(route, "path", None)
    if path:
        print(",".join(sorted(methods or [])), path)

print("API_IMPORT_CHECK_OK")
PY
