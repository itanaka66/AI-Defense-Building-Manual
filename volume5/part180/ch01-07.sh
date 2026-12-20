# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 180 — Chapter 1: Preparing the Test Authorizations
# Section: 1.3 Sending Tests
# Run on: VM 230
# Script 7 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_transport_integration.py"); s=p.read_text(); old="""DIGEST = "b" * 64
TOKEN = json.dumps({"payload": {"token_expires_at": 2000000000, "block_expires_at": 1797033900}, "signature": "test-signature"}, separators=(",", ":"))
"""; new="""JTI = "a" * 64
PAYLOAD = {
    "operation_id": OPERATION_ID,
    "jti": JTI,
    "token_expires_at": 2000000000,
    "block_expires_at": 1797033900,
}
CANONICAL_PAYLOAD = json.dumps(
    PAYLOAD, sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False
).encode("utf-8")
DIGEST = __import__("hashlib").sha256(CANONICAL_PAYLOAD).hexdigest()
TOKEN = json.dumps(
    {"payload": PAYLOAD, "signature": "test-signature"},
    sort_keys=True,
    separators=(",", ":"),
    ensure_ascii=False,
)
"""; assert old in s; s=s.replace(old,new).replace("jti=\"a\" * 64", "jti=JTI"); p.write_text(s)'
