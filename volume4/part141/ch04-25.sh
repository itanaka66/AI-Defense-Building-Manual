# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.5 Loading the App to Check
# Run on: VM 230
# Script 25 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the FastAPI route structure and registration of the new API
# Changes: none

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from app.main import app; print([(type(route).__name__, getattr(route, "path", None)) for route in app.routes])'
