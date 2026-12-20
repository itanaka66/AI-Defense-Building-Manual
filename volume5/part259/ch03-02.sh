# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 259 — Chapter 3: inspect Without Authorization
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import sqlite3

db = sqlite3.connect(
    "file:/opt/ai-defense-manager/data/ai-defense.db?mode=ro",
    uri=True
)
for table in (
    "firewall_authorization_outbox",
    "firewall_claim_outbox",
    "firewall_claim_notification_outbox",
    "firewall_inspect_attempts",
    "firewall_inspect_evidence",
    "execution_records",
    "execution_verifications",
):
    print(f"{table}={db.execute('SELECT COUNT(*) FROM ' + table).fetchone()[0]}")
db.close()
PY
