# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 170 — Chapter 3: Tests
# Section: 3.2 Taking Out unknown Entries
# Run on: VM 230
# Script 4 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_outbox_state.py"); s=p.read_text(); old="    get_pending_authorizations,\n"; new="    get_pending_authorizations,\n    get_unknown_authorizations,\n"; assert s.count(old)==1; s=s.replace(old,new,1); anchor="    def test_claim_pending_moves_record_to_unknown(self):\n"; insert="""    def test_get_unknown_returns_claimed_record_without_mutation(self):
        self.conn.execute("BEGIN IMMEDIATE")
        claim_pending_authorization(
            self.conn,
            operation_id=self.operation_id,
            request_digest="b" * 64,
        )
        self.conn.commit()

        before = self.conn.execute(
            "SELECT status FROM firewall_authorization_outbox"
        ).fetchone()["status"]
        rows = get_unknown_authorizations(self.conn)
        after = self.conn.execute(
            "SELECT status FROM firewall_authorization_outbox"
        ).fetchone()["status"]

        self.assertEqual(len(rows), 1)
        self.assertEqual(rows[0]["operation_id"], self.operation_id)
        self.assertEqual(rows[0]["request_digest"], "b" * 64)
        self.assertEqual(rows[0]["status"], "unknown")
        self.assertEqual(before, "unknown")
        self.assertEqual(after, "unknown")
        self.assertFalse(self.conn.in_transaction)

    def test_get_unknown_returns_empty_for_pending_record(self):
        self.assertEqual(get_unknown_authorizations(self.conn), [])

    def test_get_unknown_rejects_active_transaction(self):
        self.conn.execute("BEGIN IMMEDIATE")
        with self.assertRaises(AuthorizationOutboxError):
            get_unknown_authorizations(self.conn)
        self.conn.rollback()

    def test_get_unknown_rejects_invalid_limit(self):
        for limit in (0, 101, True, "10"):
            with self.subTest(limit=limit):
                with self.assertRaises(AuthorizationOutboxError):
                    get_unknown_authorizations(self.conn, limit=limit)

"""; assert s.count(anchor)==1; s=s.replace(anchor,insert+anchor,1); p.write_text(s); print("UPDATED: four get_unknown_authorizations tests added")'
