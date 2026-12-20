# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 200 — Chapter 3: Adjusting the Tests
# Section: 3.1 Tests with a Real SQLite DB
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_transport_integration.py"); s=p.read_text(); old="    initialize_schema,\n)\n"; new="    initialize_schema,\n)\nfrom app.services.firewall_claim_outbox import initialize_schema as initialize_claim_schema\n"; assert s.count(old)==1; p.write_text(s.replace(old,new,1)); print("IMPORT_UPDATED")'
