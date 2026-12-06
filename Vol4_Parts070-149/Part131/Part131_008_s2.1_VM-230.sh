# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm that an invalid JSON structure raises AttributeError
# Changes: none

/opt/ai-defense-manager/venv/bin/python -c 'payload = []; print(payload.get("alerts"))'
