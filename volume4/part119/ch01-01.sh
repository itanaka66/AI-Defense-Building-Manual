# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 119 — Chapter 1: Tests for the Token CLI
# Section: 1.1 Creating the Tests
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create new automated tests for the API token CLI
# Changes: yes (only the shadow's tests/test_api_tokens_cli.py)

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat > tests/test_api_tokens_cli.py <<'PY'
import contextlib
import io
import sys
import unittest
from unittest.mock import patch

from app.cli import api_tokens as cli


class TestApiTokensCli(unittest.TestCase):
    def run_cli(self, args):
        stdout = io.StringIO()
        stderr = io.StringIO()
        with (
            patch.object(sys, "argv", ["aidm-api-token", *args]),
            contextlib.redirect_stdout(stdout),
            contextlib.redirect_stderr(stderr),
        ):
            result = cli.main()
        return result, stdout.getvalue(), stderr.getvalue()

    @patch("app.cli.api_tokens._write_token_file")
    @patch("app.cli.api_tokens.issue_token")
    @patch("app.cli.api_tokens.initialize_api_token_store")
    @patch("app.cli.api_tokens._require_root")
    def test_issue_does_not_print_plaintext(
        self, root, initialize, issue, write_file
    ):
        issue.return_value = ("a" * 32, "secret-plaintext")
        result, output, _ = self.run_cli([
            "issue", "--name", "test",
            "--principal-id", "test-principal",
            "--scopes", "analyze",
            "--output", "/root/test-token",
        ])
        self.assertEqual(result, 0)
        self.assertIn("TOKEN_ISSUED=YES", output)
        self.assertIn("TOKEN_VALUE=NOT_DISPLAYED", output)
        self.assertNotIn("secret-plaintext", output)
        write_file.assert_called_once_with(
            "secret-plaintext", cli.Path("/root/test-token")
        )

    @patch("app.cli.api_tokens.revoke_token")
    @patch("app.cli.api_tokens._write_token_file", side_effect=OSError("write failed"))
    @patch("app.cli.api_tokens.issue_token")
    @patch("app.cli.api_tokens.initialize_api_token_store")
    @patch("app.cli.api_tokens._require_root")
    def test_write_failure_revokes_issued_token(
        self, root, initialize, issue, write_file, revoke
    ):
        issue.return_value = ("b" * 32, "secret-plaintext")
        result, output, error = self.run_cli([
            "issue", "--name", "test",
            "--principal-id", "test-principal",
            "--scopes", "analyze",
            "--output", "/root/test-token",
        ])
        self.assertEqual(result, 1)
        revoke.assert_called_once_with("b" * 32, actor="uid:0")
        self.assertNotIn("secret-plaintext", output + error)

    @patch("app.cli.api_tokens.list_tokens")
    @patch("app.cli.api_tokens.initialize_api_token_store")
    @patch("app.cli.api_tokens._require_root")
    def test_list_does_not_display_secret(
        self, root, initialize, list_tokens
    ):
        list_tokens.return_value = [{
            "token_id": "c" * 32,
            "name": "test",
            "scopes": ["read"],
            "created_at": "2026-11-29",
            "expires_at": "2026-12-29",
            "revoked_at": None,
            "last_used_at": None,
            "principal_id": "test-principal",
        }]
        result, output, _ = self.run_cli(["list"])
        self.assertEqual(result, 0)
        self.assertIn("PRINCIPAL_ID=test-principal", output)
        self.assertIn("TOKEN_SECRET_VALUES=NOT_STORED_OR_DISPLAYED", output)

    @patch("app.cli.api_tokens.revoke_token", return_value=True)
    @patch("app.cli.api_tokens.initialize_api_token_store")
    @patch("app.cli.api_tokens._require_root")
    def test_revoke_command(self, root, initialize, revoke):
        result, output, _ = self.run_cli([
            "revoke", "--token-id", "d" * 32
        ])
        self.assertEqual(result, 0)
        self.assertIn("TOKEN_REVOKED= YES", output)
        revoke.assert_called_once_with("d" * 32, actor="uid:0")

    @patch(
        "app.cli.api_tokens._require_root",
        side_effect=PermissionError("root required"),
    )
    def test_non_root_is_rejected(self, root):
        result, output, error = self.run_cli(["list"])
        self.assertEqual(result, 1)
        self.assertIn("PermissionError", error)


if __name__ == "__main__":
    unittest.main()
PY
