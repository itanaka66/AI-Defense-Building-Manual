# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 161 — Chapter 2: Tests
# Section: 2.2 Fixing the Tests
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_signer.py"); s=p.read_text(); old="        initialize_schema(self.conn)\n\n        self.private_key"; new="        initialize_schema(self.conn)\n        self.conn.commit()\n\n        self.private_key"; assert old in s; p.write_text(s.replace(old,new,1))'
