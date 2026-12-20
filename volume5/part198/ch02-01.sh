# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 198 — Chapter 2: Uniqueness of Rights
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && cp -a tests/test_firewall_claim_outbox.py tests/test_firewall_claim_outbox.py.pre-uniqueness && ./venv/bin/python - <<'PY'
import ast
from pathlib import Path

path = Path("tests/test_firewall_claim_outbox.py")
source = path.read_text()
anchor = '\nif __name__ == "__main__": unittest.main()\n'
if source.count(anchor) != 1:
    raise SystemExit("EXPECTED_TEST_ANCHOR_NOT_FOUND")

addition = '''
    def test_enqueue_same_claim_is_idempotent(self):
        self.c.execute("BEGIN IMMEDIATE")
        row = enqueue_claim(
            self.c,
            operation_id=self.op,
            request_digest=self.digest,
            claim_id=self.cid,
            created_at="2026-12-15T00:00:00Z",
        )
        self.c.commit()
        self.assertEqual(row["status"], "pending")
        self.assertEqual(
            self.c.execute("SELECT COUNT(*) FROM firewall_claim_outbox").fetchone()[0],
            1,
        )

    def test_enqueue_same_operation_with_different_claim_id_is_rejected(self):
        other_claim_id = "33333333-3333-4333-8333-333333333333"
        self.c.execute("BEGIN IMMEDIATE")
        with self.assertRaises(FirewallClaimOutboxError):
            enqueue_claim(
                self.c,
                operation_id=self.op,
                request_digest=self.digest,
                claim_id=other_claim_id,
                created_at="2026-12-15T00:00:00Z",
            )
        self.c.rollback()
        row = self.c.execute(
            "SELECT claim_id FROM firewall_claim_outbox WHERE operation_id = ?",
            (self.op,),
        ).fetchone()
        self.assertEqual(row["claim_id"], self.cid)

    def test_enqueue_different_operation_with_duplicate_claim_id_is_rejected(self):
        other_operation_id = "44444444-4444-4444-8444-444444444444"
        self.c.execute(
            "INSERT INTO firewall_authorization_outbox VALUES (?, ?, ?)",
            (other_operation_id, self.digest, "registered"),
        )
        self.c.commit()
        self.c.execute("BEGIN IMMEDIATE")
        with self.assertRaises(sqlite3.IntegrityError):
            enqueue_claim(
                self.c,
                operation_id=other_operation_id,
                request_digest=self.digest,
                claim_id=self.cid,
                created_at="2026-12-15T00:02:00Z",
            )
        self.c.rollback()
        self.assertEqual(
            self.c.execute("SELECT COUNT(*) FROM firewall_claim_outbox").fetchone()[0],
            1,
        )
'''

updated = source.replace(anchor, "\n" + addition + anchor)
ast.parse(updated)
path.write_text(updated)
print("SOURCE_UPDATED")
print("AST_PARSE_PASS")
PY
