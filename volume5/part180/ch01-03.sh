# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 180 — Chapter 1: Preparing the Test Authorizations
# Section: 1.2 State Management Tests
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_outbox_state.py"); s=p.read_text(); s=s.replace("import json\nimport sqlite3\nimport unittest\n", "import hashlib\nimport json\nimport sqlite3\nimport unittest\n"); old="""        enqueue_authorization(
            self.conn,
            operation_id=self.operation_id,
            execution_id=self.execution_id,
            jti="a" * 64,
            token="stored-signed-token",
            request_digest="b" * 64,
            created_at="2026-12-12T00:00:00Z",
        )
"""; new="""        self.jti = "a" * 64
        payload = {
            "operation_id": self.operation_id,
            "jti": self.jti,
            "token_expires_at": 2000000000,
            "block_expires_at": 1797033900,
        }
        canonical = json.dumps(payload, sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False).encode("utf-8")
        self.request_digest = hashlib.sha256(canonical).hexdigest()
        self.token = json.dumps(
            {"payload": payload, "signature": "test-signature"},
            sort_keys=True,
            separators=(",", ":"),
            ensure_ascii=False,
        )
        enqueue_authorization(
            self.conn,
            operation_id=self.operation_id,
            execution_id=self.execution_id,
            jti=self.jti,
            token=self.token,
            request_digest=self.request_digest,
            created_at="2026-12-12T00:00:00Z",
        )
"""; assert old in s; s=s.replace(old,new).replace("request_digest=\"b\" * 64", "request_digest=self.request_digest").replace("request_digest=\"b\" * 64,", "request_digest=self.request_digest,").replace("== \"b\" * 64", "== self.request_digest").replace("== \"stored-signed-token\"", "== self.token"); p.write_text(s)'
