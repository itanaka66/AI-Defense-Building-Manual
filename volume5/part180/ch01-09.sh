# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 180 — Chapter 1: Preparing the Test Authorizations
# Section: 1.3 Sending Tests
# Run on: VM 230
# Script 9 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
p = Path("tests/test_firewall_authorization_transport.py")
s = p.read_text()
old = """import json
from contextlib import contextmanager"""
new = """import hashlib
import json
from contextlib import contextmanager"""
assert old in s
s = s.replace(old, new, 1)
old = """OPERATION_ID = "11111111-1111-4111-8111-111111111111"
DIGEST = "b" * 64
"""
new = """OPERATION_ID = "11111111-1111-4111-8111-111111111111"
JTI = "a" * 64
PAYLOAD = {
    "operation_id": OPERATION_ID,
    "jti": JTI,
    "token_expires_at": 2000000000,
    "block_expires_at": 200,
}
CANONICAL_PAYLOAD = json.dumps(
    PAYLOAD, sort_keys=True, separators=(",", ":"),
    ensure_ascii=False, allow_nan=False,
).encode("utf-8")
DIGEST = hashlib.sha256(CANONICAL_PAYLOAD).hexdigest()
TOKEN = json.dumps(
    {"payload": PAYLOAD, "signature": "test-signature"},
    sort_keys=True, separators=(",", ":"), ensure_ascii=False,
)
"""
assert old in s
s = s.replace(old, new, 1)
old = """            jti="a" * 64,
            token=json.dumps({"payload": {"jti": "a" * 64, "block_expires_at": 200}, "signature": "test-signature"}, separators=(",", ":")),
            request_digest=DIGEST,"""
new = """            jti=JTI,
            token=TOKEN,
            request_digest=DIGEST,"""
assert old in s
s = s.replace(old, new, 1)
p.write_text(s)
print("PATCHED: transport integration fixture uses canonical token digest")
'
