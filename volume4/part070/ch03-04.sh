# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 70 — Chapter 3: The Threat Analysis Agent
# Section: 3.3 All Tests
# Run on: VM 230
# Script 4 of chapter 3 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== VM230: COMPLETE AGENT UNIT TEST SUITE ====="

PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  discover -s "$ROOT/tests" \
  -p 'test_*.py' \
  -v

echo
echo "===== AGENT FILE INVENTORY ====="
find "$ROOT/app/agents" -maxdepth 1 -type f \
  -printf '%M %u:%g %f\n' | sort

echo
echo "===== TEST FILE INVENTORY ====="
find "$ROOT/tests" -maxdepth 1 -type f \
  -name 'test_*.py' -printf '%M %u:%g %f\n' | sort

echo
echo "FULL_TEST_SUITE=PASSED"
echo "SERVICE_RESTARTED=NO"
echo "DATABASE_CONTENT_READ=NO"
echo "OLLAMA_REQUEST_SENT=NO"
