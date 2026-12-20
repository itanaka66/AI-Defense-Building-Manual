# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 168 — Chapter 2: Taking Before Sending
# Section: 2.4 When It Expires While unknown
# Run on: VM 230
# Script 13 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_outbox_state.py"); s=p.read_text(); old="    mark_authorization_registered,\n"; new="    mark_authorization_registered,\n    mark_unknown_authorization_expired,\n"; assert s.count(old)==1; s=s.replace(old,new); anchor="    def test_mark_registered_updates_pending_record(self):\n"; insert="""    def test_mark_unknown_expired_updates_unknown_record(self):
        self.conn.execute("BEGIN IMMEDIATE")
        claim_pending_authorization(
            self.conn,
            operation_id=self.operation_id,
            request_digest="b" * 64,
        )
        result = mark_unknown_authorization_expired(
            self.conn,
            operation_id=self.operation_id,
            request_digest="b" * 64,
        )
        self.assertTrue(result)
        self.conn.commit()
        row = self.conn.execute(
            "SELECT status FROM firewall_authorization_outbox"
        ).fetchone()
        self.assertEqual(row["status"], "expired")

    def test_mark_unknown_expired_retry_is_idempotent(self):
        self.conn.execute("BEGIN IMMEDIATE")
        claim_pending_authorization(
            self.conn,
            operation_id=self.operation_id,
            request_digest="b" * 64,
        )
        mark_unknown_authorization_expired(
            self.conn,
            operation_id=self.operation_id,
            request_digest="b" * 64,
        )
        self.conn.commit()
        self.conn.execute("BEGIN IMMEDIATE")
        result = mark_unknown_authorization_expired(
            self.conn,
            operation_id=self.operation_id,
            request_digest="b" * 64,
        )
        self.assertFalse(result)
        self.conn.commit()

    def test_mark_unknown_expired_rejects_pending_record(self):
        self.conn.execute("BEGIN IMMEDIATE")
        with self.assertRaises(AuthorizationOutboxError):
            mark_unknown_authorization_expired(
                self.conn,
                operation_id=self.operation_id,
                request_digest="b" * 64,
            )
        self.conn.rollback()
        self.assertEqual(len(get_pending_authorizations(self.conn)), 1)

    def test_mark_unknown_expired_requires_transaction(self):
        with self.assertRaises(AuthorizationOutboxError):
            mark_unknown_authorization_expired(
                self.conn,
                operation_id=self.operation_id,
                request_digest="b" * 64,
            )

"""; assert s.count(anchor)==1; p.write_text(s.replace(anchor,insert+anchor)); print("UPDATED: four unknown-expiry tests added")'
