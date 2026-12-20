# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 172 — Chapter 3: When Sending and Reconciliation Overlap
# Section: 3.4 Adding a Recovery Test
# Run on: VM 230
# Script 6 of chapter 3 in this part

cd /opt/ai-defense-manager && venv/bin/python -c '
from pathlib import Path
p=Path("tests/test_firewall_authorization_transport.py")
s=p.read_text()
old="""        self.conn.execute(
            "UPDATE firewall_authorization_outbox SET status = ? "
            "WHERE operation_id = ?",
            ("pending", OPERATION_ID),
        )
"""
new="""        test_token = json.dumps({
            "payload": {
                "token_expires_at": 2000,
                "jti": "a" * 64,
            },
            "signature": "test",
        }, sort_keys=True, separators=(",", ":"))
        self.conn.execute(
            "UPDATE firewall_authorization_outbox "
            "SET status = ?, token = ? WHERE operation_id = ?",
            ("pending", test_token, OPERATION_ID),
        )
"""
if s.count(old)!=1:
    raise SystemExit("EXPECTED_TEST_BLOCK_NOT_UNIQUE; file unchanged")
p.write_text(s.replace(old,new,1))
print("TOKEN_FIX_APPLIED")
'
