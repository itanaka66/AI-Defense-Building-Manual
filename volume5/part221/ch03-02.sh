# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 221 — Chapter 3: Fixing the Domain-Separation String
# Run on: LXC401
# Script 2 of chapter 3 in this part

cd /usr/local/libexec/firewall-executor-test && python3 -c 'from pathlib import Path; print(repr(next(x for x in Path("firewall_inspect_signing.py").read_text().splitlines() if x.startswith("DOMAIN ="))))' && /usr/bin/python3 -m unittest -v test_firewall_inspect_signing
