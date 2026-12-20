# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 3: Building It into the API
# Section: 3.3 Testing Saving After the Change
# Run on: ai-defense-manager VM 230 (root)
# Script 5 of chapter 3 in this part

cd /opt/ai-defense-manager && runuser -u ai-defense -- ./venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path
from datetime import datetime, timezone
from uuid import uuid4

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_event import SecurityEvent
import app.services.analysis_history as history

with tempfile.TemporaryDirectory() as tmp:
    history.DB_PATH = Path(tmp) / "test.db"
    history.initialize_database()

    event_id = uuid4()
    request = AIAnalysisRequest(
        events=[
            SecurityEvent(
                event_id=event_id,
                source="wazuh",
                observed_at=datetime.now(timezone.utc),
                severity="medium",
                rule_id="100001",
                event_category="authentication",
                event_summary="Test event",
            )
        ],
        requested_language="ja",
    )

    proposal = AIAnalysisProposal(
        summary="Test analysis",
        severity="medium",
        confidence=0.95,
        evidence_event_ids=[event_id],
        recommended_action=RecommendedAction.MONITOR,
        requires_human_approval=True,
        reasoning="Test only",
    )

    run_id = history.save_analysis(request, proposal)

    with sqlite3.connect(history.DB_PATH) as conn:
        row = conn.execute(
            "SELECT request_id, severity, evidence_count FROM analysis_runs WHERE run_id=?",
            (run_id,),
        ).fetchone()
        approval = conn.execute(
            "SELECT decision FROM action_approvals"
        ).fetchone()[0]

    assert row[0] == str(request.request_id)
    assert row[1:] == ("medium", 1)
    assert approval == "pending"

    print("REQUEST_ID_PERSISTENCE: OK")
    print("ANALYSIS_RECORD: OK")
    print("APPROVAL_DEFAULT:", approval)
    print("UPDATED_SCHEMA_TEST_OK")
PY
