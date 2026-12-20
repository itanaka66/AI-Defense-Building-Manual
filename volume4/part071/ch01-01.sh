# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 71 — Chapter 1: The Event Correlation Agent
# Section: 1.1 Available Fields
# Run on: VM 230
# Script 1 of chapter 1 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== 1. WAZUH EVENT CONVERSION ====="
sed -n '1,280p' "$ROOT/app/services/wazuh_relay.py"

echo
echo "===== 2. SECURITY EVENT MODEL ====="
sed -n '1,240p' "$ROOT/app/schemas/security_event.py"

echo
echo "===== 3. WAZUH ANALYSIS REQUEST ====="
sed -n '1,220p' "$ROOT/app/schemas/wazuh.py"

echo
echo "===== 4. EXISTING TIME AND IP CORRELATION LOGIC ====="
grep -RInE 'observed_at|source_ip|destination_ip|agent_id|event_category|timeframe|correlat' \
  "$ROOT/app" --include='*.py' 2>/dev/null | head -200 || true

echo
echo "===== 5. PYTHON RUNTIME ====="
"$ROOT/venv/bin/python" --version

echo
echo "READ_ONLY=YES"
echo "FILES_MODIFIED=NO"
echo "DATABASE_CONTENT_READ=NO"
echo "SERVICE_RESTARTED=NO"
