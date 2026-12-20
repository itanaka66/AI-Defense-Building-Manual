# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 2: Anomalies in the Response and Token Loading
# Section: 2.1 The Shape of the Response JSON
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm that an invalid JSON structure raises AttributeError
# Changes: none

/opt/ai-defense-manager/venv/bin/python -c 'payload = []; print(payload.get("alerts"))'
