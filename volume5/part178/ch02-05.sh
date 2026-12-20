# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 178 — Chapter 2: The State-Changing Function
# Section: 2.2 Adding State Change Tests
# Run on: VM 230
# Script 5 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_firewall_lifecycle.py")
s = p.read_text()
if "class TestFirewallLifecycleEngine" in s:
    raise SystemExit("ABORT: engine tests already exist")

addition = '''

class TestFirewallLifecycleEngine(unittest.TestCase):
    OPERATION_ID = "11111111-1111-4111-8111-111111111111"
    EXECUTION_ID = "22222222-2222-4222-8222-222222222222"
    DIGEST = "b" * 64
    ACTOR = "lifecycle-test-principal"
    NOW = "2026-12-13T00:00:00Z"

    def setUp(self):
        from app.services.firewall_lifecycle import (
            create_lifecycle,
            transition_lifecycle,
        )
        self.create_lifecycle = create_lifecycle
        self.transition_lifecycle = transition_lifecycle

        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA foreign_keys=ON")
        self.conn.execute(
            "CREATE TABLE execution_records (execution_id TEXT PRIMARY KEY)"
        )
        self.conn.execute(
            "INSERT INTO execution_records VALUES (?)",
            (self.EXECUTION_ID,),
        )
        self.conn.commit()
        self.conn.execute("BEGIN IMMEDIATE")
        initialize_outbox(self.conn)
        self.conn.execute(
            """
            INSERT INTO firewall_authorization_outbox
                (operation_id, execution_id, jti, token, request_digest,
                 status, created_at)
            VALUES (?, ?, ?, ?, ?, 'pending', ?)
            """,
            (
                self.OPERATION_ID, self.EXECUTION_ID, "a" * 64,
                "test-token", self.DIGEST, self.NOW,
            ),
        )
        initialize_lifecycle(self.conn)
        self.conn.commit()

    def tearDown(self):
        if self.conn.in_transaction:
            self.conn.rollback()
        self.conn.close()

    def register_outbox(self):
        self.conn.execute("BEGIN IMMEDIATE")
        self.conn.execute(
            """
            UPDATE firewall_authorization_outbox
            SET status='registered', registered_at=?, response_json='{}'
            WHERE operation_id=?
            """,
            (self.NOW, self.OPERATION_ID),
        )
        self.conn.commit()

    def create(self, event_id="33333333-3333-4333-8333-333333333333"):
        return self.create_lifecycle(
            self.conn,
            operation_id=self.OPERATION_ID,
            request_digest=self.DIGEST,
            actor_principal_id=self.ACTOR,
            occurred_at=self.NOW,
            event_id=event_id,
        )

    def transition(self, expected, new, event_id, evidence="test:evidence"):
        return self.transition_lifecycle(
            self.conn,
            operation_id=self.OPERATION_ID,
            request_digest=self.DIGEST,
            expected_status=expected,
            new_status=new,
            actor_principal_id=self.ACTOR,
            occurred_at=self.NOW,
            event_id=event_id,
            event_type="test_transition",
            evidence_ref=evidence,
        )

    def test_creation_requires_registered_outbox(self):
        self.conn.execute("BEGIN")
        with self.assertRaises(FirewallLifecycleError):
            self.create()
        self.conn.rollback()

    def test_creation_rejects_digest_mismatch(self):
        self.register_outbox()
        self.conn.execute("BEGIN")
        with self.assertRaises(FirewallLifecycleError):
            self.create_lifecycle(
                self.conn,
                operation_id=self.OPERATION_ID,
                request_digest="c" * 64,
                actor_principal_id=self.ACTOR,
                occurred_at=self.NOW,
                event_id="33333333-3333-4333-8333-333333333333",
            )
        self.conn.rollback()

    def test_valid_state_path_and_verified_timestamp(self):
        self.register_outbox()
        self.conn.execute("BEGIN")
        self.create()
        self.transition(
            "pending", "active", "44444444-4444-4444-8444-444444444444"
        )
        self.transition(
            "active", "expiry_observed",
            "55555555-5555-4555-8555-555555555555",
        )
        self.transition(
            "expiry_observed", "verifying",
            "66666666-6666-4666-8666-666666666666",
        )
        result = self.transition(
            "verifying", "completed",
            "77777777-7777-4777-8777-777777777777",
        )
        self.assertEqual(result["status"], "completed")
        self.assertEqual(result["verified_at"], self.NOW)
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM firewall_lifecycle_events"
            ).fetchone()[0],
            5,
        )
        self.assertTrue(self.conn.in_transaction)
        self.conn.rollback()

    def test_illegal_transition_rejected(self):
        self.register_outbox()
        self.conn.execute("BEGIN")
        self.create()
        with self.assertRaises(FirewallLifecycleError):
            self.transition(
                "pending", "completed",
                "44444444-4444-4444-8444-444444444444",
            )
        self.conn.rollback()

    def test_missing_evidence_rejected(self):
        self.register_outbox()
        self.conn.execute("BEGIN")
        self.create()
        with self.assertRaises(FirewallLifecycleError):
            self.transition(
                "pending", "active",
                "44444444-4444-4444-8444-444444444444",
                evidence=None,
            )
        self.conn.rollback()

    def test_event_failure_rolls_back_state_change(self):
        self.register_outbox()
        self.conn.execute("BEGIN")
        self.create()
        self.conn.commit()
        self.conn.execute("BEGIN")
        with self.assertRaises(FirewallLifecycleError):
            self.transition(
                "pending", "active",
                "33333333-3333-4333-8333-333333333333",
            )
        status = self.conn.execute(
            "SELECT status FROM firewall_lifecycle WHERE operation_id=?",
            (self.OPERATION_ID,),
        ).fetchone()["status"]
        self.assertEqual(status, "pending")
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM firewall_lifecycle_events"
            ).fetchone()[0],
            1,
        )
        self.conn.rollback()

    def test_transition_requires_caller_transaction(self):
        with self.assertRaises(FirewallLifecycleError):
            self.transition(
                "pending", "active",
                "44444444-4444-4444-8444-444444444444",
            )
''' 

p.write_text(s + addition)
print("ADDED_ENGINE_TESTS", p)
PY
