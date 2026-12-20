# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 1: Enforcing HTTPS
# Section: 1.1 Requiring HTTPS in the Settings
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: test that HTTPS is accepted and HTTP rejected for the shadow's Wazuh relay URL
# Changes: none (only creates temporary Settings instances)

cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pydantic import ValidationError
from app.core.config import Settings

https = Settings(wazuh_relay_base_url="https://192.0.2.10:8765/")
assert https.wazuh_relay_base_url.scheme == "https"
print("HTTPS: ACCEPTED")

try:
    Settings(wazuh_relay_base_url="http://192.0.2.10:8765/")
except ValidationError:
    print("HTTP: REJECTED")
else:
    raise AssertionError("HTTP URL was unexpectedly accepted")
PY
