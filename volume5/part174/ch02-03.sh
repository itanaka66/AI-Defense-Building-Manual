# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 174 — Chapter 2: Authorizations That Expired on LXC401
# Section: 2.2 Adjusting the Tests
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; import re; p=Path("tests/test_firewall_authorization_transport.py"); s=p.read_text(); pattern=r"(\"selected\": [0-9]+, \"registered\": [0-9]+, )(\"unknown\":)"; s2,n=re.subn(pattern,r"\1\"expired\": 0, \2",s); print("UPDATED_EXPECTATIONS:",n); assert n==9, "Unexpected expectation count; no file written"; p.write_text(s2)'
