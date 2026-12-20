# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 221 — Chapter 4: Loading the Private Key Safely
# Run on: LXC401
# Script 4 of chapter 4 in this part

python3 - <<'PY'
from pathlib import Path
p = Path("/usr/local/libexec/firewall-executor-test/test_firewall_inspect_signing.py")
s = p.read_text()
s = s.replace(
    "import unittest\n",
    "import os\nimport tempfile\nimport unittest\nfrom pathlib import Path\nfrom cryptography.hazmat.primitives import serialization\n"
)
s = s.replace(
    "    InspectSignatureError, create_envelope, verify_envelope,\n",
    "    InspectSignatureError, create_envelope, verify_envelope,\n    load_private_key,\n"
)
anchor = '\n\nif __name__ == "__main__":\n'
addition = '''

    def test_load_valid_root_owned_private_key(self):
        pem = self.private_key.private_bytes(
            serialization.Encoding.PEM,
            serialization.PrivateFormat.PKCS8,
            serialization.NoEncryption(),
        )
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "inspect.pem"
            path.write_bytes(pem)
            path.chmod(0o600)
            loaded = load_private_key(str(path))
            self.assertEqual(
                loaded.private_bytes(
                    serialization.Encoding.Raw,
                    serialization.PrivateFormat.Raw,
                    serialization.NoEncryption(),
                ),
                self.private_key.private_bytes(
                    serialization.Encoding.Raw,
                    serialization.PrivateFormat.Raw,
                    serialization.NoEncryption(),
                ),
            )

    def test_reject_insecure_private_key_permissions(self):
        pem = self.private_key.private_bytes(
            serialization.Encoding.PEM,
            serialization.PrivateFormat.PKCS8,
            serialization.NoEncryption(),
        )
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "inspect.pem"
            path.write_bytes(pem)
            path.chmod(0o644)
            with self.assertRaises(InspectSignatureError):
                load_private_key(str(path))

    def test_reject_private_key_symlink(self):
        pem = self.private_key.private_bytes(
            serialization.Encoding.PEM,
            serialization.PrivateFormat.PKCS8,
            serialization.NoEncryption(),
        )
        with tempfile.TemporaryDirectory() as directory:
            target = Path(directory) / "target.pem"
            link = Path(directory) / "link.pem"
            target.write_bytes(pem)
            target.chmod(0o600)
            link.symlink_to(target)
            with self.assertRaises(InspectSignatureError):
                load_private_key(str(link))
'''
if s.count(anchor) != 1:
    raise SystemExit("ABORT: test insertion point mismatch")
p.write_text(s.replace(anchor, addition + anchor))
PY
