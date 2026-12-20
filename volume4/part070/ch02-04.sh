# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 70 — Chapter 2: The Log Analysis Agent
# Section: 2.2 Fixing the Test Data
# Run on: VM 230
# Script 4 of chapter 2 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager
TEST="$ROOT/tests/test_log_analysis_agent.py"

if [ "$(id -u)" -ne 0 ]; then
    echo "ERROR: Run as root."
    exit 1
fi

python3 - <<'PY'
from pathlib import Path

path = Path("/opt/ai-defense-manager/tests/test_log_analysis_agent.py")
source = path.read_text(encoding="utf-8")

old = '''        proposal = AIAnalysisProposal(
            summary="Synthetic test summary",
            severity="low",
            confidence=0.5,
            evidence_event_ids=[],
            recommended_action=RecommendedAction.NO_ACTION,
            reasoning="Synthetic unit-test reasoning",
        )'''

new = '''        proposal = AIAnalysisProposal(
            summary="Synthetic test summary",
            severity="low",
            confidence=0.5,
            evidence_event_ids=[request.events[0].event_id],
            recommended_action=RecommendedAction.NO_ACTION,
            reasoning="Synthetic unit-test reasoning",
        )'''

if source.count(old) != 1:
    raise SystemExit("ABORT: Expected fixture not found exactly once.")

path.write_text(source.replace(old, new), encoding="utf-8")
PY

chown root:root "$TEST"
chmod 0640 "$TEST"

echo "===== VM230: LOG ANALYSIS AGENT TEST RETRY 3 ====="

"$ROOT/venv/bin/python" -m py_compile \
  "$ROOT/app/agents/log_analysis.py" "$TEST"

PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  discover -s "$ROOT/tests" \
  -p 'test_log_analysis_agent.py' \
  -v

echo
echo "AGENT_SOURCE_MODIFIED=NO"
echo "TEST_FIXTURE_UPDATED=YES"
echo "DATABASE_CONTENT_READ=NO"
echo "OLLAMA_REQUEST_SENT=NO"
echo "SERVICE_RESTARTED=NO"
