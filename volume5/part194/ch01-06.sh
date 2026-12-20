# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 194 — Chapter 1: The Module That Creates the Table
# Section: 1.3 Fixing the Registration SQL
# Run on: VM 230
# Script 6 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
p=Path("app/services/firewall_claim_outbox.py")
lines=p.read_text().splitlines()
for n,line in enumerate(lines,1):
    if 90 <= n <= 100:
        print(n, repr(line))
'
