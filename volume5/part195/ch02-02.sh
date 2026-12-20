# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 195 — Chapter 2: Rewriting the Module
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c '
from pathlib import Path
import ast

p = Path("tests/test_firewall_claim_outbox.py")
s = p.read_text(encoding="utf-8")
old = "response_json=\"{}\")"
if s.count(old) != 2:
    raise SystemExit("ABORT: expected exactly two mark_claimed calls")
s = s.replace(old, "response_json=\"{}\", now=2000000001)")
marker = "    def test_recovery_is_idempotent(self):"
if s.count(marker) != 1:
    raise SystemExit("ABORT: test insertion point mismatch")
new_test = "\n".join([
"    def test_expired_lease_requires_recovery(self):",
"        self.c.execute(\"BEGIN IMMEDIATE\")",
"        claim_pending(self.c, operation_id=self.op, request_digest=self.digest, attempted_at=\"2026-12-15T00:01:00Z\")",
"        result = mark_claimed(self.c, operation_id=self.op, request_digest=self.digest, claim_id=self.cid, claimed_at=2000000000, lease_expires_at=2000000030, response_json=\"{}\", now=2000000030)",
"        self.assertFalse(result)",
"        self.c.commit()",
"        row = self.c.execute(\"SELECT status, recovery_reason, claimed_at, lease_expires_at, response_json FROM firewall_claim_outbox\").fetchone()",
"        self.assertEqual(tuple(row), (\"recovery_required\", \"claim_lease_expired_before_confirmation\", None, None, None))",
"",
])
s = s.replace(marker, new_test + marker)
ast.parse(s, filename=str(p))
p.write_text(s, encoding="utf-8")
print("TEST_PATCH_OK")
print("new expiry test:", "test_expired_lease_requires_recovery" in s)
print("syntax: PASS")
'
