# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 114 — Chapter 1: Building the API
# Section: 1.3 Checking the Registration
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check that the dry-run API is registered in the OpenAPI definition
# Changes: none (checks only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -c '
from app.main import app

paths = [
    path for path in app.openapi()["paths"]
    if "dry-run" in path
]
print("DRY_RUN_OPENAPI_PATHS:", paths)
'
