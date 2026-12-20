# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 178 — Chapter 3: Matching the Outbox and the Type of the State
# Section: 3.1 Tests That Reproduce the Problems
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_firewall_lifecycle.py")
s = p.read_text()
addition = '''

    def test_transition_rejects_outbox_digest_mismatch(self):
        self.register_outbox()
        self.conn.execute("BEGIN")
        self.create()
        self.conn.execute(
            "UPDATE firewall_authorization_outbox SET request_digest=? WHERE operation_id=?",
            ("c" * 64, self.OPERATION_ID),
        )
        with self.assertRaises(FirewallLifecycleError):
            self.transition(
                "pending", "active",
                "44444444-4444-4444-8444-444444444444",
            )
        self.conn.rollback()

    def test_transition_rejects_non_string_status_values(self):
        self.register_outbox()
        self.conn.execute("BEGIN")
        self.create()
        for expected, new in (
            ([], "active"),
            ("pending", []),
        ):
            with self.subTest(expected=expected, new=new):
                with self.assertRaises(FirewallLifecycleError):
                    self.transition_lifecycle(
                        self.conn,
                        operation_id=self.OPERATION_ID,
                        request_digest=self.DIGEST,
                        expected_status=expected,
                        new_status=new,
                        actor_principal_id=self.ACTOR,
                        occurred_at=self.NOW,
                        event_id="44444444-4444-4444-8444-444444444444",
                        event_type="invalid_status_test",
                        evidence_ref="test:evidence",
                    )
        self.conn.rollback()
'''
if "test_transition_rejects_outbox_digest_mismatch" in s:
    raise SystemExit("Tests already present; no change made")
p.write_text(s + addition)
print("ADDED 2 lifecycle regression tests")
PY
