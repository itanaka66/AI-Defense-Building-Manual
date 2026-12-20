# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 73 — Chapter 2: Finding Where the Source IP Is Dropped
# Section: 2.2 The Fields the Relay Allows
# Run on: VM 220
# Script 2 of chapter 2 in this part

set -euo pipefail

ROOT=/opt/ai-defense-relay
cd "$ROOT"

echo "===== 1. RELAY API ROUTE ====="
grep -n -A100 -B15 -E \
  'def do_GET|async def.*alerts|/v1/alerts|alerts' \
  relay.py

echo
echo "===== 2. ALERT NORMALIZATION REFERENCES ====="
grep -n -A100 -B15 -E \
  'rule\.level|rule\.groups|agent\.id|_source|srcip|dstip|agent.*name|timestamp' \
  relay.py

echo
echo "===== 3. RELAY PROJECT FILE INVENTORY ====="
find "$ROOT" -maxdepth 3 -type f \
  ! -path '*/__pycache__/*' \
  -printf '%p\n' | sort

echo
echo "===== 4. SERVICE STATE (READ ONLY) ====="
systemctl is-active ai-defense-relay.service

echo
echo "===== RELAY MAPPING REVIEW COMPLETE ====="
