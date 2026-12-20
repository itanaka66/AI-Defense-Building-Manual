# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.5 Loading the App to Check
# Run on: VM 230
# Script 27 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check all API paths and HTTP methods of the registered routers
# Changes: none

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from app.main import app; [(print(type(item).__name__, getattr(route, "path", None), getattr(route, "methods", None))) for item in app.routes for route in getattr(getattr(item, "original_router", None), "routes", [])]'
