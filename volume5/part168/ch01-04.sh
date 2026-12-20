# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 168 — Chapter 1: Adding unknown to the Outbox
# Section: 1.2 Migration Test
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path

p = Path("tests/test_firewall_authorization_outbox_migration.py")
s = p.read_text()

old = '''        self.assertIn("'expired'", sql)
        self.assertTrue(self.conn.in_transaction)
'''
new = '''        self.assertIn("'unknown'", sql)
        self.assertIn("'expired'", sql)
        self.assertTrue(self.conn.in_transaction)
'''
assert s.count(old) == 1
s = s.replace(old, new)

old = '''    def test_schema_rejects_invalid_status_after_migration(self):
        self.migrate()
        with self.assertRaises(sqlite3.IntegrityError):
'''
new = '''    def test_schema_accepts_unknown_and_rejects_invalid_status_after_migration(self):
        self.migrate()
        self.conn.execute(
            """
            UPDATE firewall_authorization_outbox
            SET status='unknown'
            WHERE operation_id=?
            """,
            (OPERATION_ID,),
        )
        self.assertEqual(
            self.conn.execute(
                "SELECT status FROM firewall_authorization_outbox WHERE operation_id=?",
                (OPERATION_ID,),
            ).fetchone()["status"],
            "unknown",
        )
        with self.assertRaises(sqlite3.IntegrityError):
'''
assert s.count(old) == 1
s = s.replace(old, new)

p.write_text(s)
print("UPDATED: migration tests now verify unknown acceptance and invalid-status rejection")
PY
