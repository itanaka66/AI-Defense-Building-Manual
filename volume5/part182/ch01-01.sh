# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 182 — Chapter 1: Checking the Signature Format
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && venv/bin/python -c '
from pathlib import Path
import base64

outbox = Path("app/services/firewall_authorization_outbox.py")
transport = Path("app/services/firewall_authorization_transport.py")
tests = [
    Path("tests/test_firewall_authorization_transport.py"),
    Path("tests/test_firewall_authorization_outbox.py"),
    Path("tests/test_firewall_authorization_outbox_state.py"),
    Path("tests/test_firewall_authorization_transport_integration.py"),
]
for path in [outbox, transport, *tests]:
    if not path.is_file():
        raise SystemExit(f"Missing file: {path}")
signature = base64.b64encode(b"x" * 64).decode("ascii")

s = outbox.read_text()
if "import base64\n" not in s:
    s = s.replace("import hashlib\n", "import base64\nimport hashlib\n", 1)
old = """        if envelope["signature"] is not None and not isinstance(envelope["signature"], str):
            raise ValueError("Invalid token signature field")
"""
new = """        signature = envelope["signature"]
        if not isinstance(signature, str) or not signature:
            raise ValueError("Invalid token signature field")
        decoded_signature = base64.b64decode(signature, validate=True)
        if len(decoded_signature) != 64 or base64.b64encode(decoded_signature).decode("ascii") != signature:
            raise ValueError("Invalid token signature encoding")
"""
if s.count(old) != 1:
    raise SystemExit("Outbox signature validation target mismatch")
s = s.replace(old, new, 1)
outbox.write_text(s)

s = transport.read_text()
if "import base64\n" not in s:
    s = s.replace("import json\n", "import base64\nimport json\n", 1)
old = """        if not isinstance(envelope, dict) or set(envelope) != {"payload", "signature"}:
            raise ValueError("Invalid token envelope")
        payload = envelope["payload"]
"""
new = """        if not isinstance(envelope, dict) or set(envelope) != {"payload", "signature"}:
            raise ValueError("Invalid token envelope")
        signature = envelope["signature"]
        if not isinstance(signature, str) or not signature:
            raise ValueError("Invalid token signature")
        decoded_signature = base64.b64decode(signature, validate=True)
        if len(decoded_signature) != 64 or base64.b64encode(decoded_signature).decode("ascii") != signature:
            raise ValueError("Invalid token signature encoding")
        payload = envelope["payload"]
"""
if s.count(old) != 1:
    raise SystemExit("Transport signature validation target mismatch")
s = s.replace(old, new, 1)
transport.write_text(s)

for path in tests:
    s = path.read_text()
    updated = s.replace("test-signature", signature)
    if updated == s:
        raise SystemExit(f"No test signature fixture found in {path}")
    path.write_text(updated)

print("UPDATED: strict 64-byte Base64 signature format validation and test fixtures")
'
