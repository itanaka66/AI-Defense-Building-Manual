# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 233 — Chapter 3: Integrating into the Worker
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_notification_worker.py")
s = p.read_text()
s = s.replace(
    "from app.services.notification_worker import run_notification_worker\n",
    "from app.services.notification_worker import run_notification_worker\n"
    "from app.services.firewall_claim_outbox import initialize_claim_schema\n"
    "from app.services.firewall_claim_notification import "
    "initialize_firewall_claim_notification_outbox\n",
)
old = """        initialize_notification_outbox(self.db)

        with sqlite3.connect(self.db) as conn:
            enqueue_dependency_transition(
"""
new = """        initialize_notification_outbox(self.db)

        with sqlite3.connect(self.db) as conn:
            conn.execute(
                "CREATE TABLE firewall_authorization_outbox "
                "(operation_id TEXT PRIMARY KEY)"
            )
            initialize_claim_schema(conn)

        initialize_firewall_claim_notification_outbox(self.db)

        with sqlite3.connect(self.db) as conn:
            enqueue_dependency_transition(
"""
if old not in s:
    raise SystemExit("Expected test setup block not found; no changes made")
if "initialize_claim_schema" not in s:
    raise SystemExit("Claim schema import missing; no changes made")
p.write_text(s.replace(old, new, 1))
print("NOTIFICATION_WORKER_TEST_SCHEMA_SETUP_UPDATED")
PY
