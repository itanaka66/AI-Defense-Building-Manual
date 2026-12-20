# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 71 — Chapter 3: The Defense Decision Agent
# Section: 3.1 Existing Policy and Action Definitions
# Run on: VM 230
# Script 1 of chapter 3 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== VM230: DEFENSE POLICY AGENT DISCOVERY ====="

echo
echo "--- 1. Policy directory inventory ---"
find "$ROOT/app/policies" -maxdepth 3 -type f -printf '%p | %s bytes\n' 2>/dev/null | sort || true

echo
echo "--- 2. Action and policy schemas ---"
for f in \
  "$ROOT/app/schemas/action.py" \
  "$ROOT/app/schemas/analysis_proposal.py" \
  "$ROOT/app/schemas/security_event.py"; do
  if [ -f "$f" ]; then
    echo "### $f"
    sed -n '1,300p' "$f"
  fi
done

echo
echo "--- 3. Policy and approval references ---"
grep -R -n -E \
  'ApprovalStatus|ActionProposal|TEMPORARY_BLOCK_IP|requires_human_approval|policy|approve|reject|ttl_seconds|target_ip' \
  "$ROOT/app" --include='*.py' || true

echo
echo "--- 4. Existing agent inventory ---"
find "$ROOT/app/agents" -maxdepth 1 -type f -name '*.py' -printf '%f\n' | sort

echo
echo "--- 5. Existing test inventory ---"
find "$ROOT/tests" -maxdepth 1 -type f -name 'test_*.py' -printf '%f\n' | sort

echo
echo "--- 6. Main application registration (source only) ---"
sed -n '1,280p' "$ROOT/app/main.py"

echo
echo "DEFENSE_POLICY_DISCOVERY_COMPLETE"
