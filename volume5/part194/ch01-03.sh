# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 194 — Chapter 1: The Module That Creates the Table
# Section: 1.2 Fixing How the Table Definition Is Split
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
p=Path("app/services/firewall_claim_outbox.py")
s=p.read_text()
old="""        if statement.strip():
            raise FirewallClaimOutboxError("Incomplete claim outbox schema")
        if statement.strip():
            raise FirewallClaimOutboxError("Incomplete claim outbox schema")
"""
new="""        if statement.strip():
            raise FirewallClaimOutboxError("Incomplete claim outbox schema")
"""
if s.count(old) != 1:
    raise SystemExit("ABORT: duplicate checks not found exactly once")
p.write_text(s.replace(old,new,1))
print("patched:", p)
'
