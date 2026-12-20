# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 181 — Chapter 3: Adjusting the Tests
# Section: 3.1 Unifying the Test Authorizations
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
p = Path("tests/test_firewall_authorization_transport.py")
s = p.read_text()
old = """            "token": json.dumps({"payload": {"token_expires_at": 2000000000, "block_expires_at": 1797033900}, "signature": "test-signature"}, separators=(",", ":")),
"""
if s.count(old) != 1:
    raise SystemExit(f"send fixture count={s.count(old)}; no changes made")
s = s.replace(old, """            "token": TOKEN,
""", 1)
old = """            "token": json.dumps(
                {
                    "payload": {"jti": self.jti, "block_expires_at": 1797033900},
                    "signature": "test-signature",
                },
                separators=(",", ":"),
            ),
"""
if s.count(old) != 1:
    raise SystemExit(f"lookup fixture count={s.count(old)}; no changes made")
s = s.replace(old, """            "token": TOKEN,
""", 1)
old = """            "token": json.dumps({"payload": {"jti": "a" * 64, "block_expires_at": 200}, "signature": "test-signature"}, separators=(",", ":")),
"""
if s.count(old) != 1:
    raise SystemExit(f"reconcile fixture count={s.count(old)}; no changes made")
s = s.replace(old, """            "token": TOKEN,
""", 1)
old = """        test_token = json.dumps({
            "payload": {
                "token_expires_at": 2000000000,
                "block_expires_at": 1797033900,
                "jti": "a" * 64,
            },
            "signature": "test",
        }, sort_keys=True, separators=(",", ":"))
"""
if s.count(old) != 1:
    raise SystemExit(f"commit failure fixture count={s.count(old)}; no changes made")
s = s.replace(old, """        test_token = TOKEN
""", 1)
p.write_text(s)
print("UPDATED: transport test fixtures use canonical token matching OPERATION_ID, JTI and DIGEST")
'
