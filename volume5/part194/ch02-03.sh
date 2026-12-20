# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 194 — Chapter 2: Functions That Change the State
# Section: 2.2 Tests
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
import ast
p = Path("tests/test_firewall_claim_outbox.py")
if p.exists():
    raise SystemExit("ABORT: test file already exists")
src = "\n".join([
"import sqlite3",
"import unittest",
"from app.services.firewall_claim_outbox import *",
"",
"class TestClaimOutbox(unittest.TestCase):",
"    def setUp(self):",
"        self.c = sqlite3.connect(\":memory:\")",
"        self.c.row_factory = sqlite3.Row",
"        self.c.execute(\"PRAGMA foreign_keys=ON\")",
"        self.c.execute(\"CREATE TABLE firewall_authorization_outbox (operation_id TEXT PRIMARY KEY, request_digest TEXT, status TEXT)\")",
"        self.op = \"11111111-1111-4111-8111-111111111111\"",
"        self.cid = \"22222222-2222-4222-8222-222222222222\"",
"        self.digest = \"a\" * 64",
"        self.c.execute(\"INSERT INTO firewall_authorization_outbox VALUES (?, ?, ?)\", (self.op, self.digest, \"registered\"))",
"        self.c.commit()",
"        self.c.execute(\"BEGIN IMMEDIATE\")",
"        initialize_schema(self.c)",
"        enqueue_claim(self.c, operation_id=self.op, request_digest=self.digest, claim_id=self.cid, created_at=\"2026-12-15T00:00:00Z\")",
"        self.c.commit()",
"    def tearDown(self):",
"        if self.c.in_transaction: self.c.rollback()",
"        self.c.close()",
"    def test_pending_and_unknown(self):",
"        self.assertEqual(len(get_pending_claims(self.c)), 1)",
"        self.c.execute(\"BEGIN IMMEDIATE\")",
"        row = claim_pending(self.c, operation_id=self.op, request_digest=self.digest, attempted_at=\"2026-12-15T00:01:00Z\")",
"        self.assertEqual(row[\"status\"], \"unknown\")",
"        self.c.commit()",
"        self.assertEqual(get_pending_claims(self.c), [])",
"        self.assertEqual(len(get_unknown_claims(self.c)), 1)",
"    def test_unknown_cannot_be_claimed_again(self):",
"        self.c.execute(\"BEGIN IMMEDIATE\")",
"        claim_pending(self.c, operation_id=self.op, request_digest=self.digest, attempted_at=\"2026-12-15T00:01:00Z\")",
"        self.c.commit()",
"        self.c.execute(\"BEGIN IMMEDIATE\")",
"        with self.assertRaises(FirewallClaimOutboxError):",
"            claim_pending(self.c, operation_id=self.op, request_digest=self.digest, attempted_at=\"2026-12-15T00:02:00Z\")",
"        self.c.rollback()",
"    def test_mark_claimed_requires_exact_lease(self):",
"        self.c.execute(\"BEGIN IMMEDIATE\")",
"        with self.assertRaises(FirewallClaimOutboxError):",
"            mark_claimed(self.c, operation_id=self.op, request_digest=self.digest, claim_id=self.cid, claimed_at=2000000000, lease_expires_at=2000000031, response_json=\"{}\")",
"        self.c.rollback()",
"        self.c.execute(\"BEGIN IMMEDIATE\")",
"        claim_pending(self.c, operation_id=self.op, request_digest=self.digest, attempted_at=\"2026-12-15T00:01:00Z\")",
"        mark_claimed(self.c, operation_id=self.op, request_digest=self.digest, claim_id=self.cid, claimed_at=2000000000, lease_expires_at=2000000030, response_json=\"{}\")",
"        self.c.commit()",
"        row = self.c.execute(\"SELECT status, lease_expires_at FROM firewall_claim_outbox\").fetchone()",
"        self.assertEqual(tuple(row), (\"claimed\", 2000000030))",
"    def test_recovery_is_idempotent(self):",
"        self.c.execute(\"BEGIN IMMEDIATE\")",
"        self.assertTrue(mark_recovery_required(self.c, operation_id=self.op, request_digest=self.digest, reason=\"ambiguous_remote_result\"))",
"        self.c.commit()",
"        self.c.execute(\"BEGIN IMMEDIATE\")",
"        self.assertFalse(mark_recovery_required(self.c, operation_id=self.op, request_digest=self.digest, reason=\"ambiguous_remote_result\"))",
"        self.c.commit()",
"    def test_reader_rejects_active_transaction(self):",
"        self.c.execute(\"BEGIN IMMEDIATE\")",
"        with self.assertRaises(FirewallClaimOutboxError): get_pending_claims(self.c)",
"        with self.assertRaises(FirewallClaimOutboxError): get_unknown_claims(self.c)",
"        self.c.rollback()",
"",
"if __name__ == \"__main__\": unittest.main()",
]) + "\n"
ast.parse(src)
p.write_text(src)
print("created:", p, "lines:", len(src.splitlines()))
'
