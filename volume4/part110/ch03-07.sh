# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 110 — Chapter 3: Token Management Tests
# Section: 3.4 Expiry and last_used_at
# Run on: VM 230
# Script 7 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add regression tests for expiry and last_used_at updates
# Changes: shadow tests/test_api_tokens.py only

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_api_tokens.py")
source = path.read_text()

marker = '''    def test_revoke_is_idempotent_and_audited_once(self):
'''

tests = '''    def test_authenticate_rejects_expired_token(self):
        from datetime import datetime, timedelta, timezone

        token_id, plaintext = api_tokens.issue_token(
            "expired-token",
            {"read"},
            30,
            principal_id="expired-operator",
        )

        conn = sqlite3.connect(self.db_path)
        try:
            expired_at = (
                datetime.now(timezone.utc) - timedelta(seconds=1)
            ).isoformat()
            conn.execute(
                "UPDATE api_tokens SET expires_at = ? WHERE token_id = ?",
                (expired_at, token_id),
            )
            conn.commit()
        finally:
            conn.close()

        self.assertIsNone(
            api_tokens.authenticate_token(plaintext, "read")
        )

    def test_authenticate_updates_last_used_only_on_success(self):
        token_id, plaintext = api_tokens.issue_token(
            "last-used-token",
            {"read"},
            30,
            principal_id="usage-operator",
        )

        conn = sqlite3.connect(self.db_path)
        try:
            conn.execute(
                "UPDATE api_tokens SET last_used_at = NULL WHERE token_id = ?",
                (token_id,),
            )
            conn.commit()
        finally:
            conn.close()

        self.assertIsNone(
            next(
                item for item in api_tokens.list_tokens()
                if item["token_id"] == token_id
            )["last_used_at"]
        )

        self.assertIsNone(
            api_tokens.authenticate_token(plaintext, "approve")
        )

        self.assertIsNotNone(
            next(
                item for item in api_tokens.list_tokens()
                if item["token_id"] == token_id
            )["last_used_at"]
        )

'''

if source.count(marker) != 1:
    raise SystemExit("TEST_INSERTION_POINT_NOT_UNIQUE")
if "def test_authenticate_rejects_expired_token" in source:
    raise SystemExit("EXPIRY_TEST_ALREADY_EXISTS")

path.write_text(source.replace(marker, tests + marker, 1))
print("TOKEN_EXPIRY_AND_LAST_USED_TESTS_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_api_tokens.py
