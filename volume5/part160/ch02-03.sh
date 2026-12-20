# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 160 — Chapter 2: Tests and DB Initialization
# Section: 2.2 Adding It to DB Initialization
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && cp -a app/services/analysis_history.py app/services/analysis_history.py.pre-firewall-authorization-outbox-20261212 && ./venv/bin/python -c 'from pathlib import Path; p=Path("app/services/analysis_history.py"); s=p.read_text(); old="            migrate_execution_schema(conn)\n            initialize_execution_verification_schema(conn)\n"; new=old+"            from app.services.firewall_authorization_outbox import initialize_schema\n            initialize_schema(conn)\n"; assert s.count(old)==1, "Expected exactly one migration sequence"; p.write_text(s.replace(old,new,1)); print("Integrated firewall authorization outbox schema initialization")'
