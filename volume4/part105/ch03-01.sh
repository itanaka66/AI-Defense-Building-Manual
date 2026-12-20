# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 105 — Chapter 3: HTTP Integration Tests
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow tests/test_execution_verification_api.py
# Purpose: add verification API integration tests using a temporary SQLite DB and real tokens
# Changes: 1 new shadow test file. Production source, DB and services are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

FILE="tests/test_execution_verification_api.py"
if [ -e "$FILE" ]; then
  echo "TEST_FILE_ALREADY_EXISTS"
  exit 1
fi

cat > "$FILE" <<'PY'
import sqlite3
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from uuid import uuid4

from fastapi.testclient import TestClient

from app.main import app
from app.services import analysis_history, api_tokens
from app.services.execution_verification import (
    initialize_execution_verification_schema,
)


class TestExecutionVerificationAPI(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp_dir = tempfile.TemporaryDirectory(
            prefix="execution-verification-api-"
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
        conn.row_factory = sqlite3.Row
        conn.execute("PRAGMA foreign_keys = ON")
        conn.executescript("""
            CREATE TABLE execution_records (
                execution_id TEXT PRIMARY KEY,
                executor_id TEXT NOT NULL,
                status TEXT NOT NULL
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
        initialize_execution_verification_schema(conn)
        conn.commit()
        conn.close()

        api_tokens.initialize_api_token_store()

        cls.verifier_token_id, cls.verifier_token = api_tokens.issue_token(
            "independent-verifier",
            {"verify"},
            1,
            principal_id="independent-principal",
        )
        cls.executor_token_id, cls.executor_token = api_tokens.issue_token(
            "executor-verifier",
            {"verify"},
            1,
            principal_id="executor-principal",
        )

        # Avoid starting the application lifespan in this isolated test.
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
                INSERT INTO execution_records
                    (execution_id, executor_id, status)
                VALUES (?, 'executor-principal', 'succeeded')
                """,
                (self.execution_id,),
            )
            conn.commit()
        finally:
            conn.close()

    def post(self, token):
        return self.client.post(
            f"/api/v1/execution-verifications/{self.execution_id}",
            headers={"Authorization": f"Bearer {token}"},
            json={
                "result": "verified",
                "evidence_type": "manual",
                "reason": "Independent review completed",
                "evidence_ref": "review-record-2026-001",
            },
        )

    def test_independent_principal_can_verify(self):
        response = self.post(self.verifier_token)
        self.assertEqual(response.status_code, 200, response.text)
        body = response.json()
        self.assertEqual(body["verifier_id"], self.verifier_token_id)
        self.assertEqual(body["result"], "verified")

        conn = sqlite3.connect(self.db_path)
        try:
            row = conn.execute(
                """
                SELECT verifier_id, verifier_principal_id, result
                FROM execution_verifications
                WHERE execution_id = ?
                """,
                (self.execution_id,),
            ).fetchone()
        finally:
            conn.close()

        self.assertEqual(
            row,
            (self.verifier_token_id, "independent-principal", "verified"),
        )

    def test_executor_principal_is_rejected_with_403(self):
        response = self.post(self.executor_token)
        self.assertEqual(response.status_code, 403, response.text)
        self.assertEqual(
            response.json()["detail"],
            "Independent verifier required",
        )


if __name__ == "__main__":
    unittest.main()
PY

echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile "$FILE"

echo "===== API INTEGRATION TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_verification_api -v
