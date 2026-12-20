# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 103 — Chapter 2: Verification Records and the Audit Log
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow audit log design and tests
# Purpose: match the audit log and verification records using verification_id
# Read-only: match on a newly created temporary DB. No production DB or shadow source changes

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path
from unittest.mock import patch
from uuid import uuid4

from app.services import analysis_history, api_tokens
from app.services.execution_verification_service import record_execution_verification

with tempfile.TemporaryDirectory(prefix="verification-audit-") as tmp:
    db_path = Path(tmp) / "isolated.db"

    with (
        patch.object(analysis_history, "DB_PATH", db_path),
        patch.object(api_tokens, "DB_PATH", db_path),
    ):
        analysis_history.initialize_database()

        conn = sqlite3.connect(db_path)
        conn.row_factory = sqlite3.Row
        conn.execute("PRAGMA foreign_keys = ON")

        run_id = str(uuid4())
        proposal_id = str(uuid4())
        execution_id = str(uuid4())

        conn.execute(
            """INSERT INTO analysis_runs
            (run_id, request_id, created_at, severity, confidence,
             summary, recommended_action, reasoning, evidence_count)
            VALUES (?, ?, '2026-11-28T00:00:00Z', 'high', 0.9,
                    'test', 'notify', 'test', 0)""",
            (run_id, str(uuid4())),
        )
        conn.execute(
            """INSERT INTO action_proposals
            (proposal_id, run_id, action_type, requires_human_approval,
             status, created_at)
            VALUES (?, ?, 'notify', 1, 'approved',
                    '2026-11-28T00:00:00Z')""",
            (proposal_id, run_id),
        )
        conn.execute(
            """INSERT INTO execution_records
            (execution_id, proposal_id, executor_id, action_type,
             status, claimed_at)
            VALUES (?, ?, 'executor-1', 'notify', 'succeeded',
                    '2026-11-28T00:00:00Z')""",
            (execution_id, proposal_id),
        )
        conn.commit()

        result = record_execution_verification(
            conn=conn,
            execution_id=execution_id,
            verifier_id="independent-verifier",
            result="verified",
            evidence_type="system_log",
            reason="Independent verifier confirmed the log record",
            evidence_sha256="a" * 64,
        )

        audit = conn.execute(
            """SELECT actor, action, target_type, target_id, reason
            FROM audit_logs WHERE target_id = ?""",
            (result["verification_id"],),
        ).fetchone()

        print("VERIFICATION_RECORD_ID_MATCH:",
              result["verification_id"] == conn.execute(
                  "SELECT verification_id FROM execution_verifications"
              ).fetchone()[0])
        print("AUDIT_ROW_FOUND:", audit is not None)
        if audit:
            print("AUDIT_ACTOR_MATCH:", audit["actor"] == "independent-verifier")
            print("AUDIT_ACTION:", audit["action"])
            print("AUDIT_TARGET_TYPE:", audit["target_type"])
            print("AUDIT_TARGET_ID_MATCH:",
                  audit["target_id"] == result["verification_id"])
            print("AUDIT_REASON_PRESENT:", bool(audit["reason"]))

        print("AUDIT_LINKAGE_PASS:", bool(
            audit
            and audit["actor"] == "independent-verifier"
            and audit["action"] == "execution_verification_verified"
            and audit["target_type"] == "execution_verification"
            and audit["target_id"] == result["verification_id"]
            and audit["reason"]
        ))

        conn.close()
PY
