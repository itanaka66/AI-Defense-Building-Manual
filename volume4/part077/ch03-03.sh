# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 77 — Chapter 3: Token Lifecycle Tests
# Section: 3.2 Adding Tests
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python3 - <<'PY'
from pathlib import Path

cli = Path("app/cli/api_tokens.py")
source = cli.read_text(encoding="utf-8")
old = 'help="Comma-separated scopes: read,analyze",'
new = 'help="Comma-separated scopes: read,analyze,approve",'

if source.count(old) != 1:
    raise SystemExit("CLI_HELP_TARGET_NOT_UNIQUE; no files changed")

cli.write_text(source.replace(old, new), encoding="utf-8")
print("CLI_HELP_UPDATED=YES")
PY

cat > tests/test_api_tokens.py <<'PY'
import json
import subprocess
import sys
import tempfile
import unittest
from datetime import datetime, timedelta, timezone
from pathlib import Path
from unittest.mock import patch

from app.services import api_tokens


class TestApiTokenLifecycle(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(
            prefix="aidm-token-tests-"
        )
        self.db_path = Path(self.temp_dir.name) / "tokens.db"
        self.db_patch = patch.object(api_tokens, "DB_PATH", self.db_path)
        self.db_patch.start()
        api_tokens.initialize_api_token_store()

    def tearDown(self):
        self.db_patch.stop()
        self.temp_dir.cleanup()

    def issue(self, scopes=None, name="test-token", days=30):
        return api_tokens.issue_token(
            name,
            scopes if scopes is not None else {"approve"},
            days,
        )

    def test_valid_token_authenticates_with_its_scope(self):
        token_id, token = self.issue()
        self.assertTrue(api_tokens.verify_token(token, "approve"))
        self.assertEqual(len(token_id), 32)

    def test_missing_scope_is_rejected(self):
        _, token = self.issue({"read"})
        with self.assertRaises(PermissionError):
            api_tokens.verify_token(token, "approve")

    def test_expired_token_is_rejected(self):
        token_id, token = self.issue()
        expired = (
            datetime.now(timezone.utc) - timedelta(seconds=1)
        ).isoformat()

        with api_tokens._connect() as conn:
            conn.execute(
                "UPDATE api_tokens SET expires_at = ? WHERE token_id = ?",
                (expired, token_id),
            )

        self.assertFalse(api_tokens.verify_token(token, "approve"))

    def test_revoked_token_is_rejected(self):
        token_id, token = self.issue()
        self.assertTrue(api_tokens.revoke_token(token_id))
        self.assertFalse(api_tokens.verify_token(token, "approve"))

    def test_second_revocation_returns_no_change(self):
        token_id, _ = self.issue()
        self.assertTrue(api_tokens.revoke_token(token_id))
        self.assertFalse(api_tokens.revoke_token(token_id))

    def test_malformed_token_is_rejected(self):
        for token in (
            "",
            "not-a-token",
            "invalid-id.secret",
            ("g" * 32) + ".secret",
            ("a" * 32) + ".",
        ):
            with self.subTest(token_form=token[:12]):
                self.assertFalse(api_tokens.verify_token(token, "approve"))

    def test_wrong_secret_is_rejected(self):
        token_id, _ = self.issue()
        self.assertFalse(
            api_tokens.verify_token(token_id + ".wrong-secret", "approve")
        )

    def test_invalid_scope_cannot_be_issued(self):
        for scopes in (set(), {"root"}, {"approve", "admin"}):
            with self.subTest(scopes=scopes):
                with self.assertRaises(ValueError):
                    self.issue(scopes)

    def test_invalid_expiry_cannot_be_issued(self):
        for days in (0, -1, 366, True):
            with self.subTest(days=days):
                with self.assertRaises(ValueError):
                    self.issue(days=days)

    def test_token_listing_never_contains_plaintext_secret(self):
        token_id, token = self.issue()
        items = api_tokens.list_tokens()

        self.assertEqual(len(items), 1)
        self.assertEqual(items[0]["token_id"], token_id)
        self.assertEqual(items[0]["scopes"], ["approve"])
        self.assertNotIn(token, json.dumps(items))
        self.assertNotIn("secret_hash", items[0])

    def test_revoked_token_is_visible_as_revoked_without_secret(self):
        token_id, token = self.issue()
        api_tokens.revoke_token(token_id)

        item = api_tokens.list_tokens()[0]
        self.assertEqual(item["token_id"], token_id)
        self.assertIsNotNone(item["revoked_at"])
        self.assertNotIn(token, json.dumps(item))

    def test_cli_help_lists_approve_scope(self):
        result = subprocess.run(
            [
                sys.executable,
                "-m",
                "app.cli.api_tokens",
                "issue",
                "--help",
            ],
            cwd=Path.cwd(),
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("read,analyze,approve", result.stdout)


if __name__ == "__main__":
    unittest.main()
PY

echo
echo "===== TARGETED TOKEN TESTS ====="
PYTHONPATH="$PWD" ./venv/bin/python -m unittest \
    tests.test_api_tokens -v
TARGETED_EXIT=$?
echo "TARGETED_EXIT=$TARGETED_EXIT"

echo
echo "===== FULL TEST SUITE ====="
PYTHONPATH="$PWD" ./venv/bin/python -m unittest \
    discover -s tests -p 'test_*.py' -v
FULL_EXIT=$?
echo "FULL_TEST_EXIT=$FULL_EXIT"

echo
echo "===== CHANGE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
    app/cli/api_tokens.py tests/test_api_tokens.py
sha256sum app/cli/api_tokens.py tests/test_api_tokens.py

echo
echo "===== SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
    -p ActiveState -p SubState -p NRestarts

echo
echo "TARGETED_EXIT=$TARGETED_EXIT"
echo "FULL_TEST_EXIT=$FULL_EXIT"
