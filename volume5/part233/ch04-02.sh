# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 233 — Chapter 4: Adding to DB Initialization
# Run on: VM 230
# Script 2 of chapter 4 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("app/services/analysis_history.py")
s = p.read_text()
old = '''            from app.services.firewall_claim_outbox import initialize_schema as initialize_firewall_claim_outbox_schema
            initialize_firewall_claim_outbox_schema(conn)
            from app.services.firewall_lifecycle import initialize_schema as initialize_firewall_lifecycle_schema
'''
new = '''            from app.services.firewall_claim_outbox import initialize_schema as initialize_firewall_claim_outbox_schema
            initialize_firewall_claim_outbox_schema(conn)
            from app.services.firewall_claim_notification import initialize_schema as initialize_firewall_claim_notification_schema
            initialize_firewall_claim_notification_schema(conn)
            from app.services.firewall_lifecycle import initialize_schema as initialize_firewall_lifecycle_schema
'''
if old not in s:
    raise SystemExit("Expected database initialization block not found; no changes made")
p.write_text(s.replace(old, new, 1))
print("CLAIM_NOTIFICATION_SCHEMA_REGISTERED")
PY
