# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 128 — Chapter 1: File Protection in the Token CLI
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create a file for adding the 5 file protection tests
# Changes: a new temporary test file in the shadow

cd /var/tmp/ai-defense-manager-shadow || exit 1
cat > /var/tmp/test_api_token_file_security.py <<'PY'
import os
import tempfile
import unittest
from pathlib import Path

from app.cli import api_tokens as cli


ROOT_ONLY = unittest.skipUnless(
    os.geteuid() == 0,
    "Filesystem security tests require root",
)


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
        self.assertEqual(
            output.read_text(encoding="ascii"),
            "test-token-secret\n",
        )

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
PY
