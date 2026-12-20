# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 82 — Chapter 3: CLI Tests
# Section: 3.2 Adding Tests
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

cat > tests/test_api_token_cli.py <<'PY'
import contextlib
import io
import os
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from app.cli import api_tokens as cli


ROOT_ONLY = unittest.skipUnless(
    os.geteuid() == 0,
    "Filesystem security tests require root",
)


class TestApiTokenCliRootGuard(unittest.TestCase):
    def test_non_root_is_rejected(self):
        with patch.object(cli.os, "geteuid", return_value=1000):
            with self.assertRaises(PermissionError):
                cli._require_root()


@ROOT_ONLY
class TestApiTokenCliFileSecurity(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(
            prefix="aidm-cli-token-",
            dir="/root",
        )
        self.root = Path(self.temp_dir.name)
        os.chmod(self.root, 0o700)

    def tearDown(self):
        self.temp_dir.cleanup()

    def test_token_file_is_created_with_root_only_permissions(self):
        output = self.root / "token.txt"

        cli._write_token_file("test-token-secret", output)

        info = output.stat()
        self.assertEqual(info.st_uid, 0)
        self.assertEqual(info.st_mode & 0o777, 0o600)
        self.assertEqual(output.read_text(encoding="ascii"), "test-token-secret\n")

    def test_existing_file_is_never_overwritten(self):
        output = self.root / "existing.txt"
        output.write_text("original-content", encoding="ascii")
        os.chmod(output, 0o600)

        with self.assertRaises(FileExistsError):
            cli._write_token_file("replacement-secret", output)

        self.assertEqual(
            output.read_text(encoding="ascii"),
            "original-content",
        )

    def test_symlink_output_is_rejected_without_modifying_target(self):
        target = self.root / "target.txt"
        link = self.root / "token-link.txt"
        target.write_text("target-content", encoding="ascii")
        os.chmod(target, 0o600)
        link.symlink_to(target)

        with self.assertRaises(FileExistsError):
            cli._write_token_file("replacement-secret", link)

        self.assertEqual(
            target.read_text(encoding="ascii"),
            "target-content",
        )
        self.assertTrue(link.is_symlink())

    def test_symlink_directory_component_is_rejected(self):
        real_dir = self.root / "real"
        real_dir.mkdir(mode=0o700)
        link_dir = self.root / "linked"
        link_dir.symlink_to(real_dir, target_is_directory=True)

        output = link_dir / "token.txt"

        with self.assertRaises(OSError):
            cli._write_token_file("test-secret", output)

        self.assertFalse((real_dir / "token.txt").exists())

    def test_parent_directory_with_group_or_other_access_is_rejected(self):
        unsafe_dir = self.root / "unsafe"
        unsafe_dir.mkdir(mode=0o700)
        os.chmod(unsafe_dir, 0o755)

        with self.assertRaises(PermissionError):
            cli._write_token_file(
                "test-secret",
                unsafe_dir / "token.txt",
            )

        self.assertFalse((unsafe_dir / "token.txt").exists())


class TestApiTokenCliIssueFailureHandling(unittest.TestCase):
    def test_write_failure_triggers_token_revocation(self):
        output = io.StringIO()

        with (
            patch.object(cli, "_require_root"),
            patch.object(cli.os, "geteuid", return_value=0),
            patch.object(cli, "initialize_api_token_store"),
            patch.object(
                cli,
                "issue_token",
                return_value=("a" * 32, "fake-secret"),
            ) as issue,
            patch.object(cli, "_write_token_file", side_effect=OSError("write failed")),
            patch.object(cli, "revoke_token", return_value=True) as revoke,
            patch("sys.argv", [
                "aidm-api-token",
                "issue",
                "--name", "test",
                "--scopes", "read",
                "--output", "/root/test-token-output.txt",
            ]),
            contextlib.redirect_stdout(output),
            contextlib.redirect_stderr(io.StringIO()),
        ):
            result = cli.main()

        self.assertEqual(result, 1)
        issue.assert_called_once()
        revoke.assert_called_once_with("a" * 32, actor="uid:0")
        self.assertNotIn("fake-secret", output.getvalue())

    def test_success_output_never_contains_plaintext_token(self):
        output = io.StringIO()
        fake_secret = "fake-secret-that-must-not-be-printed"

        with (
            patch.object(cli, "_require_root"),
            patch.object(cli.os, "geteuid", return_value=0),
            patch.object(cli, "initialize_api_token_store"),
            patch.object(
                cli,
                "issue_token",
                return_value=("b" * 32, fake_secret),
            ),
            patch.object(cli, "_write_token_file"),
            patch("sys.argv", [
                "aidm-api-token",
                "issue",
                "--name", "test",
                "--scopes", "read",
                "--output", "/root/test-token-output.txt",
            ]),
            contextlib.redirect_stdout(output),
            contextlib.redirect_stderr(io.StringIO()),
        ):
            result = cli.main()

        self.assertEqual(result, 0)
        self.assertIn("TOKEN_ISSUED=YES", output.getvalue())
        self.assertIn("TOKEN_VALUE=NOT_DISPLAYED", output.getvalue())
        self.assertNotIn(fake_secret, output.getvalue())


if __name__ == "__main__":
    unittest.main()
PY

echo "===== 1. COMPILE CHECK ====="
venv/bin/python -m py_compile tests/test_api_token_cli.py
echo "COMPILE_EXIT=$?"

echo
echo "===== 2. CLI SECURITY TESTS ====="
venv/bin/python -m unittest -v tests.test_api_token_cli
echo "CLI_TEST_EXIT=$?"
