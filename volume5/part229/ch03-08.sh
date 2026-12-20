# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 229 — Chapter 3: Fixing the Tests
# Section: 3.1 Integration Tests
# Run on: VM 230
# Script 8 of chapter 3 in this part

python3 - <<'PY'
from pathlib import Path
import re

p = Path("tests/test_firewall_authorization_transport_integration.py")
s = p.read_text()

s = s.replace(
    "import json\n",
    "import base64\nimport json\n",
    1,
)
s = s.replace(
    "from unittest.mock import patch\n",
    "from unittest.mock import patch\n\n"
    "from cryptography.hazmat.primitives import serialization\n"
    "from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey\n",
    1,
)

pattern = r'TOKEN = json\.dumps\(.*?\n\)\n\n\nclass TestFirewallAuthorizationTransportIntegration'
replacement = '''_TEST_PRIVATE_KEY = Ed25519PrivateKey.from_private_bytes(bytes(range(32)))
_SIGNATURE = _TEST_PRIVATE_KEY.sign(b"FWAUTH1\\\\n" + CANONICAL_PAYLOAD)
TOKEN = json.dumps(
    {"payload": PAYLOAD, "signature": base64.b64encode(_SIGNATURE).decode("ascii")},
    sort_keys=True,
    separators=(",", ":"),
    ensure_ascii=False,
)


class TestFirewallAuthorizationTransportIntegration'''
s, count = re.subn(pattern, replacement, s, count=1, flags=re.DOTALL)
assert count == 1, "TOKEN block replacement did not match"

old = '''class TestFirewallAuthorizationTransportIntegration(unittest.TestCase):
    def setUp(self):
'''
new = '''class TestFirewallAuthorizationTransportIntegration(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls._original_public_key_path = transport.settings.firewall_authorization_public_key_file
        cls._key_dir = tempfile.TemporaryDirectory(prefix="aidm-auth-integration-")
        cls._public_key_path = Path(cls._key_dir.name) / "authorization.pub"
        raw_key = _TEST_PRIVATE_KEY.public_key().public_bytes(
            encoding=serialization.Encoding.Raw,
            format=serialization.PublicFormat.Raw,
        )
        cls._public_key_path.write_bytes(base64.b64encode(raw_key) + b"\\\\n")
        cls._public_key_path.chmod(0o644)
        transport.settings.firewall_authorization_public_key_file = str(cls._public_key_path)

    @classmethod
    def tearDownClass(cls):
        transport.settings.firewall_authorization_public_key_file = cls._original_public_key_path
        cls._key_dir.cleanup()

    def setUp(self):
'''
assert old in s, "test class insertion point did not match"
s = s.replace(old, new, 1)

p.write_text(s)
print("integration test Ed25519 fixture updated")
PY
