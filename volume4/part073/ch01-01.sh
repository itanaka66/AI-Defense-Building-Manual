# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 73 — Chapter 1: Tests for Rejected Actions
# Section: 1.1 How the Current Tests Are Built
# Run on: VM 230
# Script 1 of chapter 1 in this part

set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== TEST FILE: FIXTURES AND REJECTION TESTS ====="
sed -n '1,210p' tests/test_analysis_history_policy.py

echo
echo "===== TEST FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  tests/test_analysis_history_policy.py
