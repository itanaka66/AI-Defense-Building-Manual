# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 102 — Chapter 2: The Verification API
# Section: 2.2 Checking the Route
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: aidefense
# Target: shadow app
# Purpose: confirm the POST endpoint via FastAPI route resolution
# Read-only: no file or DB changes, no HTTP calls

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from starlette.routing import Match
from app.main import app

scope = {
    "type": "http",
    "http_version": "1.1",
    "method": "POST",
    "scheme": "http",
    "path": "/api/v1/execution-verifications/00000000-0000-0000-0000-000000000001",
    "raw_path": b"/api/v1/execution-verifications/00000000-0000-0000-0000-000000000001",
    "root_path": "",
    "query_string": b"",
    "headers": [],
    "server": ("127.0.0.1", 8001),
    "client": ("127.0.0.1", 12345),
    "app": app,
}

matches = []
for route in app.routes:
    match, child_scope = route.matches(scope)
    if match != Match.NONE:
        matches.append((type(route).__name__, match.name, child_scope.get("path_params")))

print("ROUTING_MATCHES:", matches)
assert any(match == "FULL" for _, match, _ in matches)
print("APP_ROUTING_RESOLUTION_OK")
PY
