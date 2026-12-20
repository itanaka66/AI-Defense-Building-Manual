# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 114 — Chapter 2: Tests
# Section: 2.1 Creating the Test File
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create the initial setup of the dry-run API tests
# Changes: shadow test file only. No changes to production

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat > tests/test_dry_run_api.py <<'EOF'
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


class TestDryRunAPI(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp_dir = tempfile.TemporaryDirectory(
            prefix="dry-run-api-"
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
        cls.execute_token_id, cls.execute_token = api_tokens.issue_token(
            "dry-run-execute-test",
            {"execute"},
            1,
            principal_id="dry-run-principal",
        )
        cls.read_token_id, cls.read_token = api_tokens.issue_token(
            "dry-run-read-test",
            {"read"},
            1,
            principal_id="read-principal",
        )

        cls.client = TestClient(app)

    @classmethod
    def tearDownClass(cls):
        cls.client.close()
        cls.token_patch.stop()
        cls.history_patch.stop()
        cls.temp_dir.cleanup()
EOF

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_dry_run_api.py
echo "PY_COMPILE_EXIT_CODE=$?"
