# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 174 — Chapter 2: Authorizations That Expired on LXC401
# Section: 2.2 Adjusting the Tests
# Run on: VM 230
# Script 4 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_transport.py"); s=p.read_text(); old=r"\"expired\""; n=s.count(old); print("FIX_ESCAPED_QUOTES:",n); assert n==9, "Unexpected count; no file written"; p.write_text(s.replace(old, "\"expired\""))'
