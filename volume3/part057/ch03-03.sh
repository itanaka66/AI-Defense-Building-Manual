# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 57 — Chapter 3: Testing in an Independent Environment
# Section: 3.2 Checking Route Registration
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== VM230: FASTAPI ROUTER REGISTRATION INSPECTION ====="

./venv/bin/python - <<'PY'
from app.main import app
from app.api.analysis import router as analysis_router
from app.api.wazuh import router as wazuh_router

def show_routes(label, obj):
    print(f"\n--- {label} ---")
    for index, route in enumerate(obj.routes):
        print(
            "INDEX=", index,
            "TYPE=", type(route).__module__ + "." + type(route).__name__,
            "PATH=", getattr(route, "path", None),
            "METHODS=", sorted(getattr(route, "methods", None) or []),
            "NAME=", getattr(route, "name", None),
        )
        if hasattr(route, "router"):
            nested = route.router
            print(
                "  NESTED_ROUTER=",
                type(nested).__module__ + "." + type(nested).__name__,
                "NESTED_ROUTE_COUNT=",
                len(getattr(nested, "routes", [])),
            )

show_routes("APP ROUTES", app)
show_routes("ANALYSIS ROUTER", analysis_router)
show_routes("WAZUH ROUTER", wazuh_router)

print("\n--- APP ROUTER REGISTRATION SOURCE ---")
from pathlib import Path
lines = Path("app/main.py").read_text().splitlines()
for i, line in enumerate(lines):
    if "include_router" in line or "FastAPI(" in line or "lifespan=" in line:
        for n in range(max(0, i - 2), min(len(lines), i + 4)):
            print(f"{n + 1:4}: {lines[n]}")

print("\n--- FASTAPI ROUTER VERSION DETAILS ---")
import fastapi
import inspect
from fastapi.routing import _IncludedRouter
print("FASTAPI_VERSION=", fastapi.__version__)
print("INCLUDED_ROUTER_CLASS=", _IncludedRouter)
print("INCLUDED_ROUTER_SOURCE=")
print(inspect.getsource(_IncludedRouter))
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("SOURCE_CHANGED=NO")
print("SERVICE_RESTARTED=NO")
PY
