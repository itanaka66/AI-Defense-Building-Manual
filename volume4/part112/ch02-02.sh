# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 112 — Chapter 2: Integration Tests
# Section: 2.1 Creating the Test File
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add imports and test DB initialization to the shadow execution API tests
# Changes: shadow tests/test_execution_api.py only

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat >> tests/test_execution_api.py <<'PY'
import sqlite3
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from uuid import uuid4

from fastapi.testclient import TestClient

from app.main import app
from app.services import analysis_history, api_tokens
from app.services.execution_gateway import initialize_execution_schema


class TestExecutionAPI(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp_dir = tempfile.TemporaryDirectory(
            prefix="execution-api-"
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
            CREATE TABLE action_proposals (
                proposal_id TEXT PRIMARY KEY,
                status TEXT NOT NULL,
                action_type TEXT NOT NULL,
                target_ip TEXT,
                ttl_seconds INTEGER,
                requires_human_approval INTEGER NOT NULL
            );

            CREATE TABLE action_approvals (
                approval_id TEXT PRIMARY KEY,
                proposal_id TEXT NOT NULL UNIQUE,
                decision TEXT NOT NULL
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
        initialize_execution_schema(conn)
        conn.commit()
        conn.close()

        api_tokens.initialize_api_token_store()

        cls.executor_token_id, cls.executor_token = (
            api_tokens.issue_token(
                "execution-api-test",
                {"execute"},
                1,
                principal_id="executor-principal",
            )
        )
        cls.other_token_id, cls.other_token = api_tokens.issue_token(
            "other-executor-test",
            {"execute"},
            1,
            principal_id="other-principal",
        )
        cls.read_token_id, cls.read_token = api_tokens.issue_token(
            "read-only-test",
            {"read"},
            1,
            principal_id="read-principal",
        )

        # Do not start the application lifespan in this isolated test.
        cls.client = TestClient(app)

    @classmethod
    def tearDownClass(cls):
        cls.client.close()
        cls.token_patch.stop()
        cls.history_patch.stop()
        cls.temp_dir.cleanup()

    def setUp(self):
        self.proposal_id = str(uuid4())
        conn = sqlite3.connect(self.db_path)
        try:
            conn.execute(
                """
                INSERT INTO action_proposals (
                    proposal_id, status, action_type, target_ip,
                    ttl_seconds, requires_human_approval
                ) VALUES (?, 'approved', 'temporary_block_ip',
                          '8.8.8.8', 300, 1)
                """,
                (self.proposal_id,),
            )
            conn.execute(
                """
                INSERT INTO action_approvals (
                    approval_id, proposal_id, decision
                ) VALUES (?, ?, 'approved')
                """,
                (str(uuid4()), self.proposal_id),
            )
            conn.commit()
        finally:
            conn.close()

    def post(self, path, token=None, json=None):
        headers = {}
        if token is not None:
            headers["Authorization"] = f"Bearer {token}"
        return self.client.post(path, headers=headers, json=json)

    def claim(self, token=None):
        return self.post(
            f"/api/v1/executions/proposals/{self.proposal_id}/claim",
            token or self.executor_token,
        )

    def db_execution(self, execution_id):
        conn = sqlite3.connect(self.db_path)
        try:
            return conn.execute(
                """
                SELECT executor_id, executor_principal_id, status
                FROM execution_records
                WHERE execution_id = ?
                """,
                (execution_id,),
            ).fetchone()
        finally:
            conn.close()
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  tests/test_execution_api.py \
  && echo "TEST_SETUP_COMPILE_OK"
