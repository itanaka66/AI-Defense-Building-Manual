# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 98 — Chapter 2: Going Through the Real Orchestrator
# Section: 2.1 Processing Order and External Connections
# Run on: VM 230
# Script 4 of chapter 2 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== SECURITY EVENT SCHEMA ====="
sed -n '1,280p' "$SHADOW/app/schemas/security_event.py"

echo
echo "===== EXISTING HTTP TEST FIXTURE ====="
grep -n -A100 -B15 -E 'SecurityEvent|AIAnalysisRequest|events|HTTP integration|test_' \
  "$SHADOW/data/security_analysis_test_fixtures.py" |
  head -220
