# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 102 — Chapter 2: The Verification API
# Section: 2.3 Integration Tests
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: aidefense
# Target: shadow app
# Purpose: verification API integration test including parent records
# Changes: test DB in a temporary directory only. No source changes

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import tempfile
from pathlib import Path
from unittest.mock import patch
from uuid import uuid4

from fastapi.testclient import TestClient

from app.main import app
from app.api.execution_verifications import router
from app.services import analysis_history

route = next(
    item for item in router.routes
    if getattr(item, "path", "").endswith("/{execution_id}")
)
verifier_dependency = route.dependant.dependencies[0].call

executor_id = "executor-test"
independent_verifier = "independent-verifier"
execution_id = str(uuid4())
run_id = str(uuid4())
proposal_id = str(uuid4())
now = "2026-11-28T00:00:00+00:00"

with tempfile.TemporaryDirectory(prefix="aidm-verification-test-") as temp:
    db_path = Path(temp) / "verification-test.db"

    with patch.object(analysis_history, "DB_PATH", db_path):
        analysis_history.initialize_database()

        with analysis_history._connection() as conn:
            # Create the required analysis_runs parent.
            conn.execute(
                """
                INSERT INTO analysis_runs (
                    run_id, request_id, created_at, severity, confidence,
                    summary, recommended_action, reasoning, evidence_count, status
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    run_id, str(uuid4()), now, "high", 0.9,
                    "Synthetic test", "no_action", "Test only", 0, "completed",
                ),
            )

            # Create the action_proposals parent.
            conn.execute(
                """
                INSERT INTO action_proposals (
                    proposal_id, run_id, action_type, target_ip, ttl_seconds,
                    requires_human_approval, status, created_at
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    proposal_id, run_id, "notify", None, None,
                    1, "approved", now,
                ),
            )

            # Create a terminal execution record for verification.
            conn.execute(
                """
                INSERT INTO execution_records (
                    execution_id, proposal_id, executor_id, action_type,
                    target_ip, ttl_seconds, status, claimed_at,
                    started_at, completed_at
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    execution_id, proposal_id, executor_id, "notify",
                    None, None, "succeeded", now, now, now,
                ),
            )

        app.dependency_overrides[verifier_dependency] = (
            lambda: independent_verifier
        )

        try:
            with TestClient(app) as client:
                response = client.post(
                    f"/api/v1/execution-verifications/{execution_id}",
                    json={
                        "result": "verified",
                        "evidence_type": "manual",
                        "reason": "Checked evidence; Bearer abc123 user@example.com 8.8.8.8",
                        "evidence_ref": "https://example.invalid/evidence?owner=user@example.com",
                    },
                )
                print("SUCCESS_STATUS:", response.status_code)
                assert response.status_code == 200, response.text
                verification_id = response.json()["verification_id"]

                with analysis_history._connection() as conn:
                    verification = conn.execute(
                        """
                        SELECT verifier_id, result, reason, evidence_ref
                        FROM execution_verifications
                        WHERE verification_id = ?
                        """,
                        (verification_id,),
                    ).fetchone()
                    audit = conn.execute(
                        """
                        SELECT actor, action, reason
                        FROM audit_logs
                        WHERE target_id = ?
                        """,
                        (verification_id,),
                    ).fetchone()

                assert verification is not None and audit is not None
                assert verification["verifier_id"] == independent_verifier
                assert "[REDACTED_SECRET]" in verification["reason"]
                assert "[REDACTED_EMAIL]" in verification["reason"]
                assert "[REDACTED_IP]" in verification["reason"]
                assert "[REDACTED_EMAIL]" in verification["evidence_ref"]
                assert "[REDACTED_SECRET]" in audit["reason"]
                print("PERSISTENCE_AND_SANITIZATION: PASS")

                app.dependency_overrides[verifier_dependency] = (
                    lambda: executor_id
                )
                self_check = client.post(
                    f"/api/v1/execution-verifications/{execution_id}",
                    json={
                        "result": "verified",
                        "evidence_type": "manual",
                        "reason": "Self verification attempt",
                        "evidence_ref": "test-evidence",
                    },
                )
                print("SELF_VERIFICATION_STATUS:", self_check.status_code)
                assert self_check.status_code == 403

                app.dependency_overrides[verifier_dependency] = (
                    lambda: independent_verifier
                )
                invalid = client.post(
                    f"/api/v1/execution-verifications/{execution_id}",
                    json={
                        "result": "verified",
                        "evidence_type": "manual",
                        "reason": "No evidence supplied",
                    },
                )
                print("MISSING_EVIDENCE_STATUS:", invalid.status_code)
                assert invalid.status_code == 422

                print("API_INTEGRATION_TESTS: PASS")
        finally:
            app.dependency_overrides.pop(verifier_dependency, None)
PY
