# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 233 — Chapter 3: Integrating into the Worker
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_notification_worker.py")
s = p.read_text()
old = '''        with sqlite3.connect(self.db) as conn:
            conn.execute(
                "CREATE TABLE firewall_authorization_outbox "
                "(operation_id TEXT PRIMARY KEY)"
            )
            initialize_claim_schema(conn)

        initialize_firewall_claim_notification_outbox(self.db)
'''
new = '''        with sqlite3.connect(self.db) as conn:
            conn.execute(
                "CREATE TABLE firewall_authorization_outbox "
                "(operation_id TEXT PRIMARY KEY)"
            )
            conn.execute("BEGIN IMMEDIATE")
            initialize_claim_schema(conn)
            conn.commit()

        initialize_firewall_claim_notification_outbox(self.db)
'''
if old not in s:
    raise SystemExit("Expected setup block not found; no changes made")
p.write_text(s.replace(old, new, 1))
print("CLAIM_SCHEMA_TEST_TRANSACTION_FIXED")
PY
