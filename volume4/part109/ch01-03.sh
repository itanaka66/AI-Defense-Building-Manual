# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 109 — Chapter 1: Adding a Column to the Analysis History
# Section: 1.3 Saving Tests
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow analysis_history saving
# Purpose: verify principal saving, compatibility with old calls and rejection of invalid values
# Changes: temporary DB in /tmp only. Production and the existing shadow DB are not changed

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path
from unittest.mock import patch

from app.services import analysis_history
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal
from app.schemas.security_event import SecurityEvent
from app.agents.defense_policy import DefensePolicyDecision

with tempfile.TemporaryDirectory(prefix="analysis-save-test-") as tmp:
    db_path = Path(tmp) / "analysis.db"

    with patch.object(analysis_history, "DB_PATH", db_path):
        analysis_history.initialize_database()

        event = SecurityEvent(
            source="internal",
            severity="low",
            event_category="test",
            event_summary="Shadow persistence test",
        )
        request = AIAnalysisRequest(events=[event])
        proposal = AIAnalysisProposal(
            summary="Persistence test",
            severity="low",
            confidence=0.5,
            evidence_event_ids=[event.event_id],
            recommended_action="no_action",
            reasoning="Test only",
        )
        decision = DefensePolicyDecision(
            allowed=True,
            reason="No action required",
        )

        run_with_principal = analysis_history.save_analysis(
            request, proposal, decision,
            actor_principal_id="analysis-operator",
        )
        run_without_principal = analysis_history.save_analysis(
            request, proposal, decision,
        )

        for invalid in ("", " padded ", "x" * 129, "bad\nprincipal"):
            try:
                analysis_history.save_analysis(
                    request, proposal, decision,
                    actor_principal_id=invalid,
                )
            except ValueError:
                pass
            else:
                raise AssertionError(f"Invalid principal accepted: {invalid!r}")

    conn = sqlite3.connect(db_path)
    rows = conn.execute(
        """
        SELECT run_id, actor_principal_id
        FROM analysis_runs
        ORDER BY rowid
        """
    ).fetchall()
    audit_count = conn.execute(
        "SELECT COUNT(*) FROM audit_logs WHERE actor='ai-defense-manager'"
    ).fetchone()[0]
    conn.close()

    assert (run_with_principal, "analysis-operator") in rows
    assert (run_without_principal, None) in rows
    assert len(rows) == 2
    assert audit_count == 2

    print("PRINCIPAL_PERSISTED")
    print("LEGACY_CALL_STORES_NULL")
    print("INVALID_PRINCIPALS_REJECTED")
    print("EXISTING_AUDIT_ACTOR_PRESERVED")
PY
