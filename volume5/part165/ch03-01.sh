# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 165 — Chapter 3: Tests
# Section: 3.1 Integration Tests
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_transport_integration.py"); s=p.read_text(); old='\''TOKEN = "stored-signed-token"'\''; new='\''TOKEN = json.dumps({"payload": {"token_expires_at": 2000000000}, "signature": "test-signature"}, separators=(",", ":"))'\''; assert old in s and s.count(old)==1; p.write_text(s.replace(old,new,1))'
