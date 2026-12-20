# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 110 — Chapter 3: Token Management Tests
# Section: 3.1 Basic Tests
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create basic tests for the shadow token management service
# Changes: shadow tests/test_api_tokens.py only

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat > tests/test_api_tokens.py <<'PY'
import sqlite3
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from app.services import analysis_history, api_tokens


class TestApiTokens(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(prefix="api-tokens-")
        self.db_path = Path(self.temp_dir.name) / "isolated.db"
        self.history_patch = patch.object(
            analysis_history, "DB_PATH", self.db_path
        )
        self.token_patch = patch.object(
            api_tokens, "DB_PATH", self.db_path
        )
        self.history_patch.start()
        self.token_patch.start()

        conn = sqlite3.connect(self.db_path)
        try:
            conn.execute("""
                CREATE TABLE audit_logs (
                    audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                    occurred_at TEXT NOT NULL,
                    actor TEXT NOT NULL,
                    action TEXT NOT NULL,
                    target_type TEXT NOT NULL,
                    target_id TEXT NOT NULL
                )
            """)
            conn.commit()
        finally:
            conn.close()

        api_tokens.initialize_api_token_store()

    def tearDown(self):
        self.token_patch.stop()
        self.history_patch.stop()
        self.temp_dir.cleanup()

    def test_issue_persists_principal_and_only_secret_hash(self):
        token_id, plaintext = api_tokens.issue_token(
            "test-token",
            {"read", "analyze"},
            30,
            actor="uid:0",
            principal_id="operator-01",
        )

        self.assertTrue(plaintext.startswith(token_id + "."))
        self.assertNotIn(plaintext, str(api_tokens.list_tokens()))

        conn = sqlite3.connect(self.db_path)
        try:
            row = conn.execute(
                "SELECT secret_hash, principal_id FROM api_tokens "
                "WHERE token_id = ?",
                (token_id,),
            ).fetchone()
            audit = conn.execute(
                "SELECT actor, action FROM audit_logs "
                "WHERE target_id = ?",
                (token_id,),
            ).fetchone()
        finally:
            conn.close()

        self.assertEqual(row[1], "operator-01")
        self.assertEqual(len(row[0]), 64)
        self.assertNotEqual(row[0], plaintext.split(".", 1)[1])
        self.assertEqual(audit, ("uid:0", "api_token_issued"))

    def test_list_tokens_exposes_principal_but_not_secret(self):
        token_id, plaintext = api_tokens.issue_token(
            "listed-token",
            {"read"},
            30,
            principal_id="reader-01",
        )

        item = next(
            entry for entry in api_tokens.list_tokens()
            if entry["token_id"] == token_id
        )

        self.assertEqual(item["principal_id"], "reader-01")
        self.assertEqual(item["scopes"], ["read"])
        self.assertNotIn("secret", item)
        self.assertNotIn(plaintext, str(item))

    def test_revoke_is_idempotent_and_audited_once(self):
        token_id, _ = api_tokens.issue_token(
            "revocable-token",
            {"read"},
            30,
            principal_id="reader-02",
        )

        self.assertTrue(api_tokens.revoke_token(token_id, actor="uid:0"))
        self.assertFalse(api_tokens.revoke_token(token_id, actor="uid:0"))

        conn = sqlite3.connect(self.db_path)
        try:
            count = conn.execute(
                "SELECT COUNT(*) FROM audit_logs "
                "WHERE target_id = ? AND action = 'api_token_revoked'",
                (token_id,),
            ).fetchone()[0]
        finally:
            conn.close()

        self.assertEqual(count, 1)


if __name__ == "__main__":
    unittest.main()
PY

echo "API_TOKEN_TEST_FILE_CREATED"
