# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 73 — Chapter 2: Finding Where the Source IP Is Dropped
# Section: 2.1 The Conversion on VM 230
# Run on: VM 230
# Script 1 of chapter 2 in this part

set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== 1. WAZUH RELAY CONVERSION IMPLEMENTATION ====="
grep -n -A130 -B15 -E \
  '^def _convert_alert|^def _severity|^async def fetch_wazuh_events' \
  app/services/wazuh_relay.py

echo
echo "===== 2. SECURITY EVENT SCHEMA ====="
sed -n '1,240p' app/schemas/security_event.py

echo
echo "===== 3. WAZUH RELAY TEST INVENTORY ====="
find tests -maxdepth 1 -type f \
  -iname '*wazuh*' -printf '%f\n' | sort

echo
echo "===== 4. WAZUH FIELD EXTRACTION REFERENCES ====="
grep -RInE \
  --include='*.py' \
  'source_ip|destination_ip|agent_name|srcip|dstip|agent.*name|data\.src|data\.dst|full_log' \
  app/services app/schemas tests

echo
echo "===== 5. RELAY CONFIGURATION REFERENCES (VALUES OMITTED) ====="
grep -RInE \
  --include='*.py' \
  'WAZUH|wazuh|INDEXER|indexer|_source|fields' \
  app/services/wazuh_relay.py app/core

echo
echo "===== READ-ONLY WAZUH MAPPING REVIEW COMPLETE ====="
