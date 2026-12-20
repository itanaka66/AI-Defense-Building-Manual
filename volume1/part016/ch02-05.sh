# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 16 — Chapter 2: Fetching from the Relay and Converting to SecurityEvent
# Section: 2.4 Adding Settings
# Run on: ai-defense-manager VM 230 (root)
# Script 5 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/opt/ai-defense-manager/app/core/config.py")
s = p.read_text()

marker = '    analysis_timeout_seconds: int = Field(default=60, ge=1, le=600)\n'
addition = '''    analysis_timeout_seconds: int = Field(default=60, ge=1, le=600)

    wazuh_relay_base_url: HttpUrl = "https://192.168.0.220:8765/"
    wazuh_relay_ca_file: str = "/etc/ai-defense-manager/credentials/relay-ca.crt"
    wazuh_relay_token_file: str = "/etc/ai-defense-manager/credentials/relay-api.token"
    wazuh_relay_timeout_seconds: int = Field(default=15, ge=1, le=60)
'''

if "wazuh_relay_base_url" in s:
    raise SystemExit("Relay settings already exist; no changes made")
if marker not in s:
    raise SystemExit("Expected insertion point not found; no changes made")

p.write_text(s.replace(marker, addition, 1))
print("WAZUH_RELAY_SETTINGS_ADDED")
PY
