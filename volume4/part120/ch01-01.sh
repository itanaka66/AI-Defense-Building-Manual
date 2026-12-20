# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 120 — Chapter 1: Compatibility of verify_token()
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add real-DB compatibility tests for the old verify_token API
# Changes: only the shadow's test file

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_api_tokens.py")
source = path.read_text()

marker = "    def test_authenticate_returns_authenticated_identity(self):\n"

test = '''    def test_verify_token_preserves_legacy_contract_and_last_used(self):
        token_id, plaintext = api_tokens.issue_token(
            "legacy-verify-token",
            {"read"},
            30,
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

        with self.assertRaises(PermissionError):
            api_tokens.verify_token(plaintext, "approve")

        self.assertIsNone(
            next(
                item for item in api_tokens.list_tokens()
                if item["token_id"] == token_id
            )["last_used_at"]
        )

        self.assertTrue(api_tokens.verify_token(plaintext, "read"))

        self.assertIsNotNone(
            next(
                item for item in api_tokens.list_tokens()
                if item["token_id"] == token_id
            )["last_used_at"]
        )

'''

if marker not in source:
    raise SystemExit("TEST_INSERTION_POINT_NOT_FOUND")

if "test_verify_token_preserves_legacy_contract_and_last_used" in source:
    raise SystemExit("TEST_ALREADY_EXISTS")

path.write_text(source.replace(marker, test + marker, 1))
print("LEGACY_VERIFY_TEST_ADDED")
PY
