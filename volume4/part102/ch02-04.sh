# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 102 — Chapter 2: The Verification API
# Section: 2.4 Real Bearer Tokens
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: aidefense
# Target: shadow app
# Purpose: verification API authentication test with real Bearer tokens
# Changes: test DB in a temporary directory only. No source or production DB changes

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import tempfile
from pathlib import Path
from unittest.mock import patch
from uuid import uuid4

from fastapi.testclient import TestClient

from app.main import app
from app.services import analysis_history, api_tokens

now = "2026-11-28T00:00:00+00:00"

with tempfile.TemporaryDirectory(prefix="aidm-real-auth-") as temp:
    db_path = Path(temp) / "auth-test.db"

    with (
        patch.object(analysis_history, "DB_PATH", db_path),
        patch.object(api_tokens, "DB_PATH", db_path),
    ):
        analysis_history.initialize_database()
        api_tokens.initialize_api_token_store()

        # Create one independent verification token and one read-only token.
        verify_id, verify_secret = api_tokens.issue_token(
            name="temporary-verifier-test",
            scopes={"verify"},
            expires_in_days=1,
            actor="test-setup",
        )
        read_id, read_secret = api_tokens.issue_token(
            name="temporary-read-test",
            scopes={"read"},
            expires_in_days=1,
            actor="test-setup",
        )

        # Create the minimum valid parent chain in the temporary database.
        run_id = str(uuid4())
        proposal_id = str(uuid4())
        execution_id = str(uuid4())

        with analysis_history._connection() as conn:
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
            conn.execute(
                """
                INSERT INTO execution_records (
                    execution_id, proposal_id, executor_id, action_type,
                    target_ip, ttl_seconds, status, claimed_at,
                    started_at, completed_at
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    execution_id, proposal_id, "different-executor",
                    "notify", None, None, "succeeded", now, now, now,
                ),
            )

        payload = {
            "result": "verified",
            "evidence_type": "manual",
            "reason": "Authenticated API verification test",
            "evidence_ref": "synthetic-test-evidence",
        }
        endpoint = f"/api/v1/execution-verifications/{execution_id}"

        with TestClient(app) as client:
            verified = client.post(
                endpoint,
                headers={"Authorization": f"Bearer {verify_secret}"},
                json=payload,
            )
            print("VERIFY_SCOPE_STATUS:", verified.status_code)
            assert verified.status_code == 200, verified.text
            assert verified.json()["verifier_id"] == verify_id
            print("REAL_BEARER_VERIFICATION: PASS")

            read_only = client.post(
                endpoint,
                headers={"Authorization": f"Bearer {read_secret}"},
                json=payload,
            )
            print("READ_ONLY_SCOPE_STATUS:", read_only.status_code)
            assert read_only.status_code == 403

            invalid = client.post(
                endpoint,
                headers={"Authorization": "Bearer invalid.invalid"},
                json=payload,
            )
            print("INVALID_TOKEN_STATUS:", invalid.status_code)
            assert invalid.status_code == 401

            missing = client.post(endpoint, json=payload)
            print("MISSING_TOKEN_STATUS:", missing.status_code)
            assert missing.status_code == 401

        # Confirm that only the successful verify token created a record.
        with analysis_history._connection() as conn:
            count = conn.execute(
                "SELECT COUNT(*) FROM execution_verifications"
            ).fetchone()[0]
            print("VERIFICATION_RECORD_COUNT:", count)
            assert count == 1

        print("REAL_AUTH_INTEGRATION_TESTS: PASS")
PY
