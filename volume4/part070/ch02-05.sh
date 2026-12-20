# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 70 — Chapter 2: The Log Analysis Agent
# Section: 2.3 Checking the Contents
# Run on: VM 230
# Script 5 of chapter 2 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== 1. AGENT SOURCE ====="
sed -n '1,240p' "$ROOT/app/agents/log_analysis.py"

echo
echo "===== 2. AGENT UNIT TEST ====="
sed -n '1,260p' "$ROOT/tests/test_log_analysis_agent.py"

echo
echo "===== 3. AGENT PACKAGE FILES ====="
find "$ROOT/app/agents" -maxdepth 2 -type f \
  ! -path '*/__pycache__/*' -printf '%M %u:%g %p\n' | sort

echo
echo "===== 4. PROJECT CHANGE STATUS ====="
if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git -C "$ROOT" status --short
else
    echo "NOT_A_GIT_WORKTREE"
fi

echo
echo "READ_ONLY=YES"
echo "SERVICE_RESTARTED=NO"
echo "DATABASE_CONTENT_READ=NO"
