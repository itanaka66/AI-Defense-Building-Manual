# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 112 — Chapter 3: Safety Checks
# Section: 3.1 Routes
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check registration of the 5 routes of the shadow execution API
# Changes: none (read-only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.main import app

expected = {
    ("POST", "/api/v1/executions/proposals/{proposal_id}/claim"),
    ("POST", "/api/v1/executions/{execution_id}/start"),
    ("POST", "/api/v1/executions/{execution_id}/finish"),
    ("POST", "/api/v1/executions/{execution_id}/cancel"),
    ("POST", "/api/v1/executions/{execution_id}/confirm-cancel"),
}

actual = set()

for included in app.router.routes:
    router = getattr(included, "original_router", None)
    routes = getattr(router, "routes", [included])
    for route in routes:
        path = getattr(route, "path", None)
        methods = getattr(route, "methods", set()) or set()
        if path and path.startswith("/api/v1/executions/"):
            for method in methods:
                actual.add((method, path))

for method, path in sorted(actual):
    print(f"{method} {path}")

missing = expected - actual
unexpected = actual - expected

print("EXPECTED_ROUTE_COUNT:", len(expected))
print("ACTUAL_ROUTE_COUNT:", len(actual))

if missing:
    print("MISSING_ROUTES:", sorted(missing))
if unexpected:
    print("UNEXPECTED_ROUTES:", sorted(unexpected))

if missing or unexpected:
    raise SystemExit("EXECUTION_ROUTE_CHECK_FAILED")

print("EXECUTION_ROUTE_CHECK_OK")
PY
