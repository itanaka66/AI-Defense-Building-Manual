# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 177 — Chapter 2: Adding Them to DB Initialization
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("app/services/analysis_history.py"); s=p.read_text(); old="            from app.services.firewall_authorization_outbox import initialize_schema\n            initialize_schema(conn)\n\n            violations = conn.execute(\"PRAGMA foreign_key_check\").fetchall()"; new="            from app.services.firewall_authorization_outbox import initialize_schema\n            initialize_schema(conn)\n            from app.services.firewall_lifecycle import initialize_schema as initialize_firewall_lifecycle_schema\n            initialize_firewall_lifecycle_schema(conn)\n\n            violations = conn.execute(\"PRAGMA foreign_key_check\").fetchall()"; assert s.count(old)==1, "REFUSED: expected initialization block not found exactly once"; p.write_text(s.replace(old,new)); print("UPDATED",p)'
