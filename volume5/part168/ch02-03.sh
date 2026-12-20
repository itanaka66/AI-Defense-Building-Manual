# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 168 — Chapter 2: Taking Before Sending
# Section: 2.2 Tests for the Taking Function
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_outbox_state.py"); s=p.read_text(); anchor="    def test_mark_registered_updates_pending_record(self):\n"; insert="""    def test_claim_pending_moves_record_to_unknown(self):
        self.conn.execute("BEGIN IMMEDIATE")
        record = claim_pending_authorization(
            self.conn,
            operation_id=self.operation_id,
            request_digest="b" * 64,
        )
        self.assertEqual(record["status"], "unknown")
        self.assertEqual(record["token"], "stored-signed-token")
        self.conn.commit()
        self.assertEqual(get_pending_authorizations(self.conn), [])

    def test_claim_pending_rejects_second_claim(self):
        self.conn.execute("BEGIN IMMEDIATE")
        claim_pending_authorization(
            self.conn,
            operation_id=self.operation_id,
            request_digest="b" * 64,
        )
        self.conn.commit()
        self.conn.execute("BEGIN IMMEDIATE")
        with self.assertRaises(AuthorizationOutboxError):
            claim_pending_authorization(
                self.conn,
                operation_id=self.operation_id,
                request_digest="b" * 64,
            )
        self.conn.rollback()

    def test_claim_pending_rejects_digest_mismatch(self):
        self.conn.execute("BEGIN IMMEDIATE")
        with self.assertRaises(AuthorizationOutboxError):
            claim_pending_authorization(
                self.conn,
                operation_id=self.operation_id,
                request_digest="c" * 64,
            )
        self.conn.rollback()

    def test_claim_pending_requires_transaction(self):
        with self.assertRaises(AuthorizationOutboxError):
            claim_pending_authorization(
                self.conn,
                operation_id=self.operation_id,
                request_digest="b" * 64,
            )

    def test_claim_pending_rollback_restores_pending(self):
        self.conn.execute("BEGIN IMMEDIATE")
        claim_pending_authorization(
            self.conn,
            operation_id=self.operation_id,
            request_digest="b" * 64,
        )
        self.conn.rollback()
        rows = get_pending_authorizations(self.conn)
        self.assertEqual(len(rows), 1)
        self.assertEqual(rows[0]["status"], "pending")

"""; assert s.count(anchor)==1; p.write_text(s.replace(anchor,insert+anchor)); print("UPDATED: five atomic claim tests added")'
