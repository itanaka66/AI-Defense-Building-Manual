# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 168 — Chapter 2: Taking Before Sending
# Section: 2.3 Registering Only from unknown
# Run on: VM 230
# Script 8 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_outbox_state.py"); s=p.read_text(); anchor="    def test_mark_registered_requires_transaction(self):\n"; insert="""    def test_mark_registered_rejects_pending_without_claim(self):
        self.conn.execute("BEGIN IMMEDIATE")
        with self.assertRaises(AuthorizationOutboxError):
            mark_authorization_registered(
                self.conn,
                operation_id=self.operation_id,
                request_digest="b" * 64,
                response_json=self.response,
                registered_at="2026-12-12T00:01:00Z",
            )
        self.conn.rollback()
        rows = get_pending_authorizations(self.conn)
        self.assertEqual(len(rows), 1)
        self.assertEqual(rows[0]["status"], "pending")

"""; assert s.count(anchor)==1; p.write_text(s.replace(anchor,insert+anchor)); print("UPDATED: direct pending-to-registered rejection test added")'
