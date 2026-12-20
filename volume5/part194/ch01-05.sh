# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 194 — Chapter 1: The Module That Creates the Table
# Section: 1.3 Fixing the Registration SQL
# Run on: VM 230
# Script 5 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
p=Path("app/services/firewall_claim_outbox.py")
s=p.read_text()
old="""            "VALUES (?, ?, ?, pending, ?) ON CONFLICT(operation_id) DO NOTHING",
            (operation_id, request_digest, claim_id, created_at),
"""
new="""            "VALUES (?, ?, ?, ?, ?) ON CONFLICT(operation_id) DO NOTHING",
            (operation_id, request_digest, claim_id, "pending", created_at),
"""
if s.count(old) != 1:
    raise SystemExit("ABORT: expected INSERT fragment not found exactly once")
p.write_text(s.replace(old,new,1))
print("patched:", p)
'
