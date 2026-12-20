# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 180 — Chapter 1: Preparing the Test Authorizations
# Section: 1.1 Outbox Tests
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_outbox.py"); s=p.read_text(); old="""        self.record = {
            "operation_id": "11111111-1111-4111-8111-111111111111",
            "execution_id": "22222222-2222-4222-8222-222222222222",
            "jti": "a" * 64,
            "token": "signed-token-example",
            "request_digest": "b" * 64,
            "created_at": "2026-12-12T00:00:00Z",
        }
"""; new="""        operation_id = "11111111-1111-4111-8111-111111111111"
        jti = "a" * 64
        token, request_digest = make_token(operation_id, jti)
        self.record = {
            "operation_id": operation_id,
            "execution_id": "22222222-2222-4222-8222-222222222222",
            "jti": jti,
            "token": token,
            "request_digest": request_digest,
            "created_at": "2026-12-12T00:00:00Z",
        }
"""; assert old in s; p.write_text(s.replace(old,new))'
