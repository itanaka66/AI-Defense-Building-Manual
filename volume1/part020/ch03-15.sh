# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 3: Masking the Saved Summaries Too
# Section: 3.6 Checking Saving with a Temporary DB
# Run on: ai-defense-manager VM 230 (root)
# Script 15 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path
from uuid import uuid4

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal
from app.schemas.security_event import SecurityEvent
import app.services.analysis_history as history

original_db_path = history.DB_PATH

try:
    with tempfile.TemporaryDirectory(prefix="ai-defense-privacy-test-") as tmp:
        history.DB_PATH = Path(tmp) / "test.db"
        history.initialize_database()

        event_id = uuid4()
        request = AIAnalysisRequest(
            events=[
                SecurityEvent(
                    source="wazuh",
                    severity="low",
                    rule_id="TEST-001",
                    event_category="authentication",
                    event_summary=(
                        "Login from 203.0.113.10 "
                        "email=user@example.com "
                        "password='test secret value' "
                        "api_key=example-secret-123"
                    ),
                )
            ]
        )
        event_id = request.events[0].event_id

        proposal = AIAnalysisProposal(
            summary="Synthetic privacy test",
            severity="low",
            confidence=0.95,
            evidence_event_ids=[event_id],
            recommended_action="no_action",
            target_ip=None,
            ttl_seconds=None,
            requires_human_approval=False,
            reasoning="Test only. No action required.",
        )

        run_id = history.save_analysis(request, proposal)

        with sqlite3.connect(history.DB_PATH) as conn:
            row = conn.execute(
                "SELECT event_summary FROM analysis_evidence WHERE run_id = ?",
                (run_id,),
            ).fetchone()

        assert row is not None
        saved = row[0]

        for secret in (
            "203.0.113.10",
            "user@example.com",
            "test secret value",
            "example-secret-123",
        ):
            assert secret not in saved, f"Unmasked value found: {secret}"

        assert "[REDACTED_IP]" in saved
        assert "[REDACTED_EMAIL]" in saved
        assert saved.count("[REDACTED_SECRET]") == 2

        print("SQLITE_SAVED_SUMMARY:", saved)
        print("SQLITE_SECRET_REDACTION: OK")
        print("SQLITE_TEMP_DB_TEST: PASSED")

finally:
    history.DB_PATH = original_db_path
PY
