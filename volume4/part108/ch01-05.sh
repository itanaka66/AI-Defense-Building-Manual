# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 108 — Chapter 1: Recovery
# Section: 1.3 Tests
# Run on: VM 230
# Script 5 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow tests/test_recovery_api.py
# Purpose: add principal independence and old-record rejection tests for the recovery API
# Changes: shadow test file only. Production is not changed

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_recovery_api.py")
assert not path.exists(), "Test file already exists"

content = '''import sqlite3
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from uuid import uuid4

from fastapi.testclient import TestClient

from app.main import app
from app.services import analysis_history, api_tokens


class TestRecoveryAPI(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp_dir = tempfile.TemporaryDirectory(
            prefix="recovery-api-"
        )
        cls.db_path = Path(cls.temp_dir.name) / "isolated.db"

        cls.history_patch = patch.object(
            analysis_history, "DB_PATH", cls.db_path
        )
        cls.token_patch = patch.object(
            api_tokens, "DB_PATH", cls.db_path
        )
        cls.history_patch.start()
        cls.token_patch.start()

        conn = sqlite3.connect(cls.db_path)
        conn.executescript("""
            CREATE TABLE execution_records (
                execution_id TEXT PRIMARY KEY,
                executor_id TEXT NOT NULL,
                executor_principal_id TEXT,
                status TEXT NOT NULL,
                completed_at TEXT
            );

            CREATE TABLE audit_logs (
                audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                occurred_at TEXT NOT NULL,
                actor TEXT NOT NULL,
                action TEXT NOT NULL,
                target_type TEXT NOT NULL,
                target_id TEXT NOT NULL,
                reason TEXT
            );
        """)
        conn.commit()
        conn.close()

        api_tokens.initialize_api_token_store()

        cls.recovery_token_id, cls.recovery_token = api_tokens.issue_token(
            "independent-recovery",
            {"recovery"},
            1,
            principal_id="independent-recovery-principal",
        )
        cls.executor_token_id, cls.executor_token = api_tokens.issue_token(
            "executor-recovery",
            {"recovery"},
            1,
            principal_id="executor-principal",
        )

        cls.client = TestClient(app)

    @classmethod
    def tearDownClass(cls):
        cls.client.close()
        cls.token_patch.stop()
        cls.history_patch.stop()
        cls.temp_dir.cleanup()

    def setUp(self):
        self.execution_id = str(uuid4())
        conn = sqlite3.connect(self.db_path)
        try:
            conn.execute(
                """
                INSERT INTO execution_records (
                    execution_id, executor_id, executor_principal_id,
                    status, completed_at
                ) VALUES (?, 'shared-executor-label',
                          'executor-principal', 'recovery_required', NULL)
                """,
                (self.execution_id,),
            )
            conn.commit()
        finally:
            conn.close()

    def post(self, token):
        return self.client.post(
            f"/api/v1/recovery/{self.execution_id}/resolve",
            headers={"Authorization": f"Bearer {token}"},
            json={
                "resolution": "failed",
                "reason": "Independent recovery review completed",
                "external_state_confirmed": True,
            },
        )

    def test_independent_principal_can_resolve_recovery(self):
        response = self.post(self.recovery_token)
        self.assertEqual(response.status_code, 200, response.text)
        body = response.json()
        self.assertEqual(body["status"], "failed")
        self.assertEqual(body["recovery_actor"], self.recovery_token_id)

        conn = sqlite3.connect(self.db_path)
        try:
            row = conn.execute(
                """
                SELECT actor, action, target_id, reason
                FROM audit_logs
                WHERE target_id = ?
                """,
                (self.execution_id,),
            ).fetchone()
        finally:
            conn.close()

        self.assertEqual(row[0], self.recovery_token_id)
        self.assertEqual(row[1], "execution_recovery_resolved_failed")
        self.assertEqual(row[2], self.execution_id)
        self.assertEqual(row[3], "Independent recovery review completed")

    def test_executor_principal_is_rejected_with_403(self):
        response = self.post(self.executor_token)
        self.assertEqual(response.status_code, 403, response.text)
        self.assertEqual(
            response.json()["detail"],
            "Recovery requires an independently authenticated operator",
        )

    def test_legacy_execution_without_principal_is_rejected_with_403(self):
        conn = sqlite3.connect(self.db_path)
        try:
            conn.execute(
                """
                UPDATE execution_records
                SET executor_principal_id = NULL
                WHERE execution_id = ?
                """,
                (self.execution_id,),
            )
            conn.commit()
        finally:
            conn.close()

        response = self.post(self.recovery_token)
        self.assertEqual(response.status_code, 403, response.text)

        conn = sqlite3.connect(self.db_path)
        try:
            status = conn.execute(
                "SELECT status FROM execution_records WHERE execution_id = ?",
                (self.execution_id,),
            ).fetchone()[0]
        finally:
            conn.close()

        self.assertEqual(status, "recovery_required")


if __name__ == "__main__":
    unittest.main()
'''

path.write_text(content)
print("RECOVERY_API_TEST_FILE_CREATED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_recovery_api.py
