# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 78 — Chapter 1: Checking the Approval API Routes
# Section: 1.2 Route Registration
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. FASTAPI ROUTE MATCH TEST ====="
./venv/bin/python - <<'PY'
from uuid import uuid4
from starlette.routing import Match
from app.main import app

paths = [
    f"/api/v1/approvals/{uuid4()}/approve",
    f"/api/v1/approvals/{uuid4()}/reject",
]

for path in paths:
    scope = {
        "type": "http",
        "http_version": "1.1",
        "method": "POST",
        "scheme": "http",
        "path": path,
        "raw_path": path.encode(),
        "root_path": "",
        "query_string": b"",
        "headers": [],
        "server": ("127.0.0.1", 8000),
        "client": ("127.0.0.1", 12345),
    }

    matches = []
    for route in app.router.routes:
        match, child_scope = route.matches(scope)
        if match != Match.NONE:
            matches.append({
                "type": type(route).__name__,
                "match": match.name,
                "path": child_scope.get("path"),
                "endpoint": getattr(
                    child_scope.get("endpoint"), "__name__", None
                ),
            })

    print(f"PATH={path}")
    print(f"MATCHES={matches}")
    if not matches:
        raise SystemExit("ROUTE_MATCH=FAIL")

print("ROUTE_MATCH=PASS")
PY

echo
echo "===== 2. FASTAPI VERSION ====="
./venv/bin/python -c 'import fastapi; print("FASTAPI_VERSION=" + fastapi.__version__)'

echo
echo "===== 3. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts
