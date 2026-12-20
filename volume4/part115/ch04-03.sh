# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 115 — Chapter 4: The State of the Shadow API
# Section: 4.2 Checking with TestClient
# Run on: VM 230
# Script 3 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: directly verify the dry-run route registration and authentication response
# Changes: none (inspection with TestClient only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -c '
from fastapi.testclient import TestClient
from app.main import app

target = "/api/v1/executions/proposals/00000000-0000-4000-8000-000000000001/dry-run"

print("OPENAPI_URL:", app.openapi_url)
print("ROUTE_MATCHES:")
for route in app.routes:
    if getattr(route, "path", None) and "dry-run" in route.path:
        print(route.path, getattr(route, "methods", None))

with TestClient(app) as client:
    response = client.post(target)
    print("HTTP_STATUS_WITHOUT_TOKEN:", response.status_code)
    print("RESPONSE:", response.text[:300])
'
