# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 194 — Chapter 3: Adding It to DB Initialization
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
p=Path("app/services/analysis_history.py")
s=p.read_text()
old="""            from app.services.firewall_authorization_outbox import initialize_schema
            initialize_schema(conn)
            from app.services.firewall_lifecycle import initialize_schema as initialize_firewall_lifecycle_schema
"""
new="""            from app.services.firewall_authorization_outbox import initialize_schema
            initialize_schema(conn)
            from app.services.firewall_claim_outbox import initialize_schema as initialize_firewall_claim_outbox_schema
            initialize_firewall_claim_outbox_schema(conn)
            from app.services.firewall_lifecycle import initialize_schema as initialize_firewall_lifecycle_schema
"""
if s.count(old) != 1:
    raise SystemExit("ABORT: expected initialization sequence not found exactly once")
p.write_text(s.replace(old,new))
print("claim outbox initialization integrated")
'
