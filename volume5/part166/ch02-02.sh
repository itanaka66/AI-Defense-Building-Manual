# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 166 — Chapter 2: Adjusting the Tests
# Section: 2.1 Unit Tests
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_transport.py"); s=p.read_text(); old="            {\"action\": \"authorize\", \"token\": \"exact-stored-token\"},\n"; new="            {\"action\": \"authorize\", \"token\": self.record[\"token\"]},\n"; assert s.count(old)==1, "assertion anchor mismatch"; p.write_text(s.replace(old,new,1)); print("Updated expected SSH payload assertion")'
