# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 70 — Chapter 1: Examining the Existing Structure
# Section: 1.2 Source Listing and AI Analysis Structure
# Run on: VM 230
# Script 4 of chapter 1 in this part

set -uo pipefail

ROOT=/opt/ai-defense-manager

echo "===== VM230: AI ANALYSIS ARCHITECTURE DISCOVERY ====="

echo
echo "--- 1. Existing package directories ---"
find "$ROOT/app" -maxdepth 3 -type d -print | sort

echo
echo "--- 2. API route and function declarations ---"
grep -nE '^[[:space:]]*@|^[[:space:]]*(async )?def |^[[:space:]]*class ' \
  "$ROOT/app/api/analysis.py" \
  "$ROOT/app/api/wazuh.py" \
  "$ROOT/app/main.py" || true

echo
echo "--- 3. Service function and class declarations ---"
grep -nE '^[[:space:]]*(async )?def |^[[:space:]]*class ' \
  "$ROOT/app/services/ai_analysis.py" \
  "$ROOT/app/services/event_sanitizer.py" \
  "$ROOT/app/services/wazuh_relay.py" \
  "$ROOT/app/services/analysis_history.py" || true

echo
echo "--- 4. Schema declarations ---"
grep -nE '^[[:space:]]*class ' \
  "$ROOT/app/schemas/"*.py || true

echo
echo "--- 5. Test file inventory ---"
find "$ROOT/tests" -maxdepth 5 -type f -printf '%P\n' | sort

echo
echo "SOURCE_CONTENT_DUMP=NO"
echo "SECRETS_READ=NO"
echo "FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
