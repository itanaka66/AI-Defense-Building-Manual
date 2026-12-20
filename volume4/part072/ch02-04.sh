# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 72 — Chapter 2: Examining the API and How History Is Saved
# Section: 2.2 The Problem with Saving History
# Run on: VM 230
# Script 4 of chapter 2 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== VM230: ANALYSIS HISTORY POLICY SAFETY ====="

echo
echo "--- 1. Complete save_analysis implementation ---"
sed -n '303,470p' "$ROOT/app/services/analysis_history.py"

echo
echo "--- 2. Analysis history tests ---"
find "$ROOT/tests" -maxdepth 1 -type f -name '*.py' -print | sort
grep -R -n -E 'save_analysis|action_proposals|analysis_runs' \
  "$ROOT/tests" --include='*.py' || true

echo
echo "--- 3. Action proposal status handling in application source ---"
grep -R -n -E 'approval_status|action_proposals|not_required|pending|rejected' \
  "$ROOT/app" --include='*.py' | head -200

echo
echo "ANALYSIS_HISTORY_POLICY_SAFETY_DISCOVERY_COMPLETE"
