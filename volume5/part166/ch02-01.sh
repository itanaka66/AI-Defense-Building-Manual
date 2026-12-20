# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 166 — Chapter 2: Adjusting the Tests
# Section: 2.1 Unit Tests
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_transport.py"); s=p.read_text(); old="            \"token\": \"exact-stored-token\",\n"; new="            \"token\": json.dumps({\"payload\": {\"token_expires_at\": 2000000000}, \"signature\": \"test-signature\"}, separators=(\",\", \":\")),\n"; assert s.count(old)==1, "token fixture anchor mismatch"; p.write_text(s.replace(old,new,1)); print("Updated SSH transport fixture to valid token envelope")'
