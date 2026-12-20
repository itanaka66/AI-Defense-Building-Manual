# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 231 — Chapter 2: Time Inversion and Invalid JSON
# Run on: VM 230
# Script 1 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_firewall_claim_outbox.py")
s = p.read_text()
marker = '\nif __name__ == "__main__": unittest.main()\n'
addition = '''
    def test_mark_claimed_rejects_now_before_claimed_at(self):
        self.c.execute("BEGIN IMMEDIATE")
        claim_pending(
            self.c, operation_id=self.op,
            request_digest=self.digest,
            attempted_at="2026-12-15T00:01:00Z",
        )
        with self.assertRaises(FirewallClaimOutboxError):
            mark_claimed(
                self.c, operation_id=self.op,
                request_digest=self.digest, claim_id=self.cid,
                claimed_at=2000000000, lease_expires_at=2000000030,
                response_json="{}", now=1999999999,
            )
        self.c.rollback()

    def test_mark_claimed_rejects_invalid_response_json(self):
        self.c.execute("BEGIN IMMEDIATE")
        claim_pending(
            self.c, operation_id=self.op,
            request_digest=self.digest,
            attempted_at="2026-12-15T00:01:00Z",
        )
        with self.assertRaises(FirewallClaimOutboxError):
            mark_claimed(
                self.c, operation_id=self.op,
                request_digest=self.digest, claim_id=self.cid,
                claimed_at=2000000000, lease_expires_at=2000000030,
                response_json="{invalid-json", now=2000000001,
            )
        self.c.rollback()

    def test_recovery_from_claimed_state_is_rejected(self):
        self.c.execute("BEGIN IMMEDIATE")
        claim_pending(
            self.c, operation_id=self.op,
            request_digest=self.digest,
            attempted_at="2026-12-15T00:01:00Z",
        )
        mark_claimed(
            self.c, operation_id=self.op,
            request_digest=self.digest, claim_id=self.cid,
            claimed_at=2000000000, lease_expires_at=2000000030,
            response_json="{}", now=2000000001,
        )
        self.c.commit()

        self.c.execute("BEGIN IMMEDIATE")
        with self.assertRaises(FirewallClaimOutboxError):
            mark_recovery_required(
                self.c, operation_id=self.op,
                request_digest=self.digest,
                reason="unexpected_recovery",
            )
        self.c.rollback()
        row = self.c.execute(
            "SELECT status FROM firewall_claim_outbox"
        ).fetchone()
        self.assertEqual(row["status"], "claimed")
'''
if s.count(marker) != 1:
    raise SystemExit("Expected insertion marker exactly once; no change made")
p.write_text(s.replace(marker, "\n" + addition + marker))
print("TEST_FILE_UPDATED")
PY
