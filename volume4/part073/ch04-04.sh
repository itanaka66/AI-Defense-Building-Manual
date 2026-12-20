# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 73 — Chapter 4: Applying It to the Relay and Fetching
# Section: 4.3 Fetching from VM 230
# Run on: VM 230
# Script 4 of chapter 4 in this part

set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. WAZUH RELAY CLIENT IMPLEMENTATION ====="
grep -nE '^(async def |def |class )|Authorization|Bearer|https?://|verify=|cert=|headers=|timeout=' \
  app/services/wazuh_relay.py \
  | sed -E 's/(Bearer[[:space:]]+)[^"'\'' ]+/\1[REDACTED]/g'

echo
echo "===== 2. RELAY SETTINGS REFERENCES ====="
grep -RInE 'WAZUH_RELAY|RELAY_URL|RELAY_TOKEN|relay.*token|relay.*url|wazuh.*relay' \
  app config \
  --include='*.py' --include='*.toml' --include='*.yaml' --include='*.yml' \
  | sed -E 's/(token|password|secret)([[:space:]]*=[[:space:]]*)[^, )]+/\1\2[REDACTED]/Ig' \
  | head -80

echo
echo "===== 3. SERVICE CREDENTIAL REFERENCES ====="
systemctl show ai-defense-manager.service \
  -p LoadCredential -p LoadCredentialEncrypted --no-pager

echo
echo "===== RELAY CLIENT DISCOVERY COMPLETE ====="
