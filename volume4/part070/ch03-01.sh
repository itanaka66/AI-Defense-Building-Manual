# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 70 — Chapter 3: The Threat Analysis Agent
# Section: 3.1 Design
# Run on: VM 230
# Script 1 of chapter 3 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== 1. ANALYSIS PROPOSAL SCHEMA ====="
sed -n '1,280p' "$ROOT/app/schemas/analysis_proposal.py"

echo
echo "===== 2. SECURITY EVENT SCHEMA ====="
sed -n '1,280p' "$ROOT/app/schemas/security_event.py"

echo
echo "===== 3. ANALYSIS REQUEST SCHEMA ====="
sed -n '1,240p' "$ROOT/app/schemas/analysis.py"

echo
echo "===== 4. OTHER SCHEMA INVENTORY ====="
find "$ROOT/app/schemas" -maxdepth 2 -type f \
  ! -path '*/__pycache__/*' -printf '%f\n' | sort

echo
echo "===== 5. POLICY AND AGENT SOURCE INVENTORY ====="
find "$ROOT/app/policies" "$ROOT/app/agents" -maxdepth 2 -type f \
  ! -path '*/__pycache__/*' -printf '%M %u:%g %p\n' 2>/dev/null | sort

echo
echo "===== 6. EXISTING THREAT-RELATED REFERENCES ====="
grep -RInE 'threat|confidence|evidence_event_ids|severity|risk_score' \
  "$ROOT/app/agents" "$ROOT/app/services" "$ROOT/app/schemas" \
  --include='*.py' 2>/dev/null | head -160 || true

echo
echo "READ_ONLY=YES"
echo "FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "DATABASE_CONTENT_READ=NO"
