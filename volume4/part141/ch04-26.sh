# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.5 Loading the App to Check
# Run on: VM 230
# Script 26 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the routers registered inside IncludedRouter and their paths
# Changes: none

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from app.main import app; [(print(type(route).__name__, vars(route))) for route in app.routes if type(route).__name__ == "_IncludedRouter"]'
