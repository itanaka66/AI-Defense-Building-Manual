# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 70 — Chapter 3: The Threat Analysis Agent
# Section: 3.1 Design
# Run on: VM 230
# Script 2 of chapter 3 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== 1. LOG ANALYSIS AGENT REFERENCES ====="
grep -RIn "LogAnalysisAgent" \
  "$ROOT/app" "$ROOT/tests" \
  --include='*.py' 2>/dev/null || true

echo
echo "===== 2. ANALYSIS API ====="
sed -n '1,260p' "$ROOT/app/api/analysis.py"

echo
echo "===== 3. WAZUH API ====="
sed -n '1,280p' "$ROOT/app/api/wazuh.py"

echo
echo "===== 4. API ROUTER REGISTRATION ====="
grep -RInE 'include_router|analysis_router|wazuh_router' \
  "$ROOT/app" --include='*.py' 2>/dev/null || true

echo
echo "===== 5. AGENT IMPORT CONVENTIONS ====="
find "$ROOT/app" -maxdepth 2 -type f -name '*.py' \
  ! -path '*/__pycache__/*' -printf '%p\n' | sort

echo
echo "READ_ONLY=YES"
echo "FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "DATABASE_CONTENT_READ=NO"
