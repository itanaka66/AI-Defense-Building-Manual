# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 16 — Chapter 3: The Fetch API
# Section: 3.1 wazuh.py (Fetch Only)
# Run on: ai-defense-manager VM 230 (root)
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m py_compile app/core/config.py app/services/wazuh_relay.py app/api/wazuh.py && ./venv/bin/python -c 'from app.api.wazuh import router; print("ROUTES:", [(r.path, sorted(r.methods)) for r in router.routes]); print("WAZUH_API_IMPORT_OK")'
