# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 3: Checks Before Putting It into Production
# Section: 3.4 Loading Settings and Routes
# Run on: VM 230
# Script 8 of chapter 3 in this part

cd /opt/ai-defense-manager

runuser -u ai-defense -- env PYTHONDONTWRITEBYTECODE=1 \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.main import app

expected = {
    "/api/v1/analysis",
    "/api/v1/wazuh/events",
    "/api/v1/wazuh/analyze",
}
found = set()

for index, wrapper in enumerate(app.router.routes):
    original = getattr(wrapper, "original_router", None)
    if original is None:
        continue

    print(f"INCLUDED_ROUTER_{index}:")
    print("  PREFIX:", getattr(original, "prefix", None))

    for route in getattr(original, "routes", []):
        path = getattr(route, "path", None)
        methods = sorted(getattr(route, "methods", []) or [])
        print(" ", ",".join(methods), path)
        if path:
            prefix = getattr(original, "prefix", "")
            found.add(prefix.rstrip("/") + path)

print("\nEXPECTED_ROUTE_CHECKS:")
for path in sorted(expected):
    print(path, "FOUND" if path in found else "MISSING")

print("ALL_EXPECTED_FOUND:", expected.issubset(found))
PY
