# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 16 — Chapter 2: Fetching from the Relay and Converting to SecurityEvent
# Section: 2.4 Adding Settings
# Run on: ai-defense-manager VM 230 (root)
# Script 6 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from app.core.config import settings

assert str(settings.wazuh_relay_base_url) == "https://192.168.0.220:8765/"
assert settings.wazuh_relay_ca_file == "/etc/ai-defense-manager/credentials/relay-ca.crt"
assert settings.wazuh_relay_token_file == "/etc/ai-defense-manager/credentials/relay-api.token"
assert settings.wazuh_relay_timeout_seconds == 15

print("RELAY_URL:", settings.wazuh_relay_base_url)
print("CA_FILE:", settings.wazuh_relay_ca_file)
print("TOKEN_FILE_CONFIGURED:", bool(settings.wazuh_relay_token_file))
print("TIMEOUT:", settings.wazuh_relay_timeout_seconds)
print("CONFIG_VALID")
PY
