# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 72 — Chapter 4: Routing the API Through the Orchestration Agent (Stage 2)
# Section: 4.4 Checking the Registered Routes
# Run on: VM 230
# Script 3 of chapter 4 in this part

set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== MAIN.PY ====="
nl -ba app/main.py | sed -n '1,155p'

echo "===== ANALYSIS ROUTER ====="
nl -ba app/api/analysis.py | sed -n '1,180p'

echo "===== WAZUH ROUTER ====="
nl -ba app/api/wazuh.py | sed -n '1,200p'

echo "===== LIVE IMPORT AND ROUTER OBJECTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" - <<'PY'
import app.main as main
import app.api.analysis as analysis
import app.api.wazuh as wazuh

print("main_file:", main.__file__)
print("analysis_file:", analysis.__file__)
print("wazuh_file:", wazuh.__file__)

for name, router in (
    ("analysis_router", analysis.router),
    ("wazuh_router", wazuh.router),
):
    print(f"\n{name}:")
    for route in router.routes:
        print(
            "path=", getattr(route, "path", None),
            "methods=", sorted(getattr(route, "methods", None) or []),
            "response_model=", getattr(
                getattr(route, "response_model", None), "__name__", None
            ),
        )

print("\napp routes:")
for route in main.app.routes:
    print(
        "path=", getattr(route, "path", None),
        "methods=", sorted(getattr(route, "methods", None) or []),
    )

print("\nOpenAPI paths:")
print(sorted(main.app.openapi().get("paths", {}).keys()))
PY

echo "ROUTER_REGISTRATION_DIAGNOSTIC_COMPLETE"
