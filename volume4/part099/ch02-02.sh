# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 99 — Chapter 2: Running a Real LLM
# Section: 2.2 Testing Only the LLM Analysis
# Run on: VM 230
# Script 2 of chapter 2 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env \
  SHADOW="$SHADOW" \
  PYTHONPATH="$SHADOW" \
  AIDM_OLLAMA_BASE_URL="http://192.168.0.180:11434/" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import asyncio
import os
import pathlib
import sys
from datetime import datetime, timezone

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)
sys.path.insert(0, str(shadow))

from app.services.analysis_history import DB_PATH
assert pathlib.Path(DB_PATH).resolve() == (
    shadow / "data" / "ai-defense-shadow.db"
).resolve(), f"Unexpected DB path: {DB_PATH}"

from app.services.ai_analysis import analyze_events, MODEL_NAME
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.security_event import SecurityEvent

assert MODEL_NAME == "qwen3:8b"

event = SecurityEvent(
    source="internal",
    observed_at=datetime.now(timezone.utc),
    severity="high",
    rule_id="SHADOW-LLM-TEST",
    agent_id="shadow-test-agent",
    agent_name="shadow-test",
    event_category="authentication",
    event_summary=(
        "Synthetic test event: multiple failed authentication attempts "
        "were observed in an isolated test scenario."
    ),
)

request = AIAnalysisRequest(
    events=[event],
    requested_language="ja",
)

print("SHADOW_SOURCE:", pathlib.Path(
    sys.modules["app.services.ai_analysis"].__file__
).resolve())
print("SHADOW_DB:", DB_PATH)
print("MODEL:", MODEL_NAME)
print("EVENT_COUNT:", len(request.events))
print("LLM_REQUEST: START")

try:
    proposal = asyncio.run(analyze_events(request))
    assert set(proposal.evidence_event_ids).issubset({event.event_id})

    print("LLM_REQUEST: PASS")
    print("PROPOSAL_SCHEMA: PASS")
    print("EVIDENCE_IDS_VALID: PASS")
    print("SEVERITY:", proposal.severity)
    print("CONFIDENCE:", proposal.confidence)
    print("RECOMMENDED_ACTION:", proposal.recommended_action.value)
    print("HUMAN_APPROVAL_REQUIRED:", proposal.requires_human_approval)
    print("SUMMARY:", proposal.summary[:500])
    print("REASONING:", proposal.reasoning[:500])
except Exception as exc:
    print("LLM_REQUEST: FAIL")
    print("ERROR_TYPE:", type(exc).__name__)
    print("ERROR:", str(exc)[:500])
    raise
PY
