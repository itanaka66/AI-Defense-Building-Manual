# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 3: Building It into the API
# Section: 3.2 Checking the Syntax and Routes
# Run on: ai-defense-manager VM 230 (root)
# Script 4 of chapter 3 in this part

cd /opt/ai-defense-manager && runuser -u ai-defense -- ./venv/bin/python - <<'PY'
from app.main import app
from app.api.analysis import router as analysis_router
from app.api.wazuh import router as wazuh_router

print("===== ANALYSIS ROUTER =====")
for route in analysis_router.routes:
    print(getattr(route, "path", None), getattr(route, "methods", None))

print("===== WAZUH ROUTER =====")
for route in wazuh_router.routes:
    print(getattr(route, "path", None), getattr(route, "methods", None))

print("===== OPENAPI PATHS =====")
for path, methods in app.openapi()["paths"].items():
    print(path, sorted(methods.keys()))

PY
