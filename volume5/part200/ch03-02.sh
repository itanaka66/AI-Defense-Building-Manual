# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 200 — Chapter 3: Adjusting the Tests
# Section: 3.1 Tests with a Real SQLite DB
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_transport_integration.py"); s=p.read_text(); old="        initialize_schema(conn)\n        enqueue_authorization(\n"; new="        initialize_schema(conn)\n        initialize_claim_schema(conn)\n        enqueue_authorization(\n"; assert s.count(old)==1, "Aborted: target location is not unique"; p.write_text(s.replace(old,new,1)); print("FIRST_TEST_SCHEMA_INITIALIZED")'
