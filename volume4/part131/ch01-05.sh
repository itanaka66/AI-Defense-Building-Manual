# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 1: Enforcing HTTPS
# Section: 1.2 Checking HTTPS Again Right Before Communicating
# Run on: VM 230
# Script 5 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add an HTTPS re-check right before Wazuh relay communication
# Changes: only the shadow's wazuh_relay.py

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("/var/tmp/ai-defense-manager-shadow/app/services/wazuh_relay.py")
source = path.read_text(encoding="utf-8")

old = """    if not 1 <= since_minutes <= 1440:
        raise ValueError("since_minutes must be between 1 and 1440")

    ca_file = Path(settings.wazuh_relay_ca_file)
"""

new = """    if not 1 <= since_minutes <= 1440:
        raise ValueError("since_minutes must be between 1 and 1440")

    if settings.wazuh_relay_base_url.scheme != "https":
        raise WazuhRelayError("Wazuh Relay URL must use HTTPS")

    ca_file = Path(settings.wazuh_relay_ca_file)
"""

if source.count(old) != 1:
    raise SystemExit("Expected insertion point not found uniquely; no changes made")

path.write_text(source.replace(old, new, 1), encoding="utf-8")
print("UPDATED:", path)
PY
