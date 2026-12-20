# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 2: A Service That Saves the History
# Section: 2.4 Testing with a Temporary DB
# Run on: ai-defense-manager VM 230 (root)
# Script 6 of chapter 2 in this part

cd /opt/ai-defense-manager && runuser -u ai-defense -- ./venv/bin/python - <<'PY'
import sqlite3
import tempfile
from datetime import datetime, timezone
from pathlib import Path
from uuid import uuid4

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_event import SecurityEvent
import app.services.analysis_history as history

with tempfile.TemporaryDirectory() as tmp:
    history.DB_PATH = Path(tmp) / "test.db"
    history.initialize_database()

    event_id = uuid4()
    event = SecurityEvent(
        event_id=event_id,
        source="wazuh",
        observed_at=datetime.now(timezone.utc),
        severity="medium",
        rule_id="100001",
        event_category="authentication",
        event_summary="Test security event",
    )

    request = AIAnalysisRequest(
        events=[event],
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
    print("SAVE_TEST: OK")
    print("RUN_ID_CREATED:", bool(run_id))

    duplicate_request = AIAnalysisRequest(
        events=[event, event],
        requested_language="ja",
    )

    try:
        history.save_analysis(duplicate_request, proposal)
        raise AssertionError("Expected transaction failure did not occur")
    except sqlite3.IntegrityError:
        print("ROLLBACK_TEST: OK")

    with sqlite3.connect(history.DB_PATH) as conn:
        tables = {
            row[0]
            for row in conn.execute(
                "SELECT name FROM sqlite_master WHERE type='table'"
            )
        }
        expected = {
            "analysis_runs",
            "analysis_evidence",
            "action_proposals",
            "action_approvals",
            "audit_logs",
        }
        assert expected.issubset(tables), tables

        counts = {
            table: conn.execute(
                f"SELECT COUNT(*) FROM {table}"
            ).fetchone()[0]
            for table in sorted(expected)
        }
        mode = conn.execute("PRAGMA journal_mode").fetchone()[0]

    print("TABLES:", sorted(expected))
    print("COUNTS:", counts)
    print("JOURNAL_MODE:", mode)

    assert counts["analysis_runs"] == 1
    assert counts["analysis_evidence"] == 1
    assert counts["action_proposals"] == 1
    assert counts["action_approvals"] == 1
    assert counts["audit_logs"] == 1
    assert mode.lower() == "wal"

print("SQLITE_HISTORY_TESTS_OK")
PY
