# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 194 — Chapter 1: The Module That Creates the Table
# Section: 1.2 Fixing How the Table Definition Is Split
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
p=Path("app/services/firewall_claim_outbox.py")
s=p.read_text()
old="""        if statement.strip():
            raise FirewallClaimOutboxError(\"Incomplete claim outbox schema\")
"""
new="""        if statement.strip():
            raise FirewallClaimOutboxError(\"Incomplete claim outbox schema\")
"""
if old not in s:
    raise SystemExit("ABORT: expected code not found")
s=s.replace(old,new,1)
old_loop="""        for line in SCHEMA.splitlines():
            statement += line + \"\\\\n\"
            if sqlite3.complete_statement(statement):
                sql = statement.strip()
                if sql:
                    conn.execute(sql)
                statement = \"\"
"""
new_loop="""        for line in SCHEMA.splitlines():
            statement += line + \"\\\\n\"
            if sqlite3.complete_statement(statement):
                sql = statement.strip()
                if sql:
                    conn.execute(sql)
                statement = \"\"
        if not statement.strip():
            statement = \"\"
"""
if old_loop not in s:
    raise SystemExit("ABORT: expected schema loop not found")
p.write_text(s.replace(old_loop,new_loop,1))
print("patched:", p)
'
