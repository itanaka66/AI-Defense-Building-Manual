# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 112 — Chapter 1: Building the API
# Section: 1.2 Registering It in main.py
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: register the execution API router in the shadow FastAPI
# Changes: shadow app/main.py only. Production is not changed

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/main.py")
source = path.read_text()

import_line = (
    "from app.api.execution_verifications import "
    "router as execution_verifications_router\n"
)
new_import = (
    import_line
    + "from app.api.executions import router as executions_router\n"
)

include_line = "app.include_router(execution_verifications_router)\n"
new_include = include_line + "app.include_router(executions_router)\n"

if source.count(import_line) != 1:
    raise SystemExit("Expected verification-router import exactly once")
if source.count(include_line) != 1:
    raise SystemExit("Expected verification-router registration exactly once")
if "from app.api.executions import" in source:
    raise SystemExit("Execution router import already exists")
if "app.include_router(executions_router)" in source:
    raise SystemExit("Execution router registration already exists")

updated = source.replace(import_line, new_import, 1)
updated = updated.replace(include_line, new_include, 1)
path.write_text(updated)

print("EXECUTION_ROUTER_REGISTERED_IN_SHADOW")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile app/main.py app/api/executions.py
