# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 229 — Chapter 3: Fixing the Tests
# Run on: VM 230
# Script 1 of chapter 3 in this part

python3 - <<'PY'
from pathlib import Path
import re

path = Path("/opt/ai-defense-manager/tests/test_firewall_authorization_transport.py")
text = path.read_text()

old_imports = """import hashlib
import json
from contextlib import contextmanager
"""
new_imports = """import base64
import hashlib
import json
import os
import tempfile
from contextlib import contextmanager

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
"""
if text.count(old_imports) != 1:
    raise SystemExit("Aborted: import position is not unique")

pattern = r'DIGEST = hashlib\.sha256\(CANONICAL_PAYLOAD\)\.hexdigest\(\)\n.*?(?=\n\ndef valid_response\(\*\*overrides\):)'
replacement = '''DIGEST = hashlib.sha256(CANONICAL_PAYLOAD).hexdigest()

_TEST_PRIVATE_KEY = Ed25519PrivateKey.from_private_bytes(bytes(range(32)))
_TEST_PUBLIC_KEY_RAW = _TEST_PRIVATE_KEY.public_key().public_bytes(
    encoding=serialization.Encoding.Raw,
    format=serialization.PublicFormat.Raw,
)
_TEST_KEY_DIR = tempfile.TemporaryDirectory(prefix="aidm-auth-test-")
_TEST_PUBLIC_KEY_PATH = os.path.join(_TEST_KEY_DIR.name, "authorization.pub")
with open(_TEST_PUBLIC_KEY_PATH, "wb") as key_file:
    key_file.write(base64.b64encode(_TEST_PUBLIC_KEY_RAW) + b"\\\\n")
os.chmod(_TEST_PUBLIC_KEY_PATH, 0o644)
transport.settings.firewall_authorization_public_key_file = _TEST_PUBLIC_KEY_PATH

_SIGNATURE = _TEST_PRIVATE_KEY.sign(b"FWAUTH1\\\\n" + CANONICAL_PAYLOAD)
TOKEN = json.dumps(
    {"payload": PAYLOAD, "signature": base64.b64encode(_SIGNATURE).decode("ascii")},
    sort_keys=True, separators=(",", ":"), ensure_ascii=False,
)'''
updated, count = re.subn(pattern, replacement, text, count=1, flags=re.S)
if count != 1:
    raise SystemExit("Aborted: cannot locate the TOKEN fixture range")

path.write_text(updated.replace(old_imports, new_imports, 1))
print("test fixtures: deterministic Ed25519 signature and temporary public key added")
PY
