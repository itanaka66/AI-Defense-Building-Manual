# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 194 — Chapter 3: Adding It to DB Initialization
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 -c '
import ast
from pathlib import Path
files=["app/services/analysis_history.py","app/services/firewall_claim_outbox.py","tests/test_firewall_claim_outbox.py"]
for name in files:
    p=Path(name)
    ast.parse(p.read_text())
    print("syntax OK:",name)
s=Path("app/services/analysis_history.py").read_text()
a=s.index("from app.services.firewall_authorization_outbox import initialize_schema")
c=s.index("initialize_firewall_claim_outbox_schema(conn)",a)
l=s.index("initialize_firewall_lifecycle_schema(conn)",a)
assert a < c < l
assert s.count("initialize_firewall_claim_outbox_schema(conn)") == 1
print("initialization order: authorization -> claim -> lifecycle")
for name in files:
    bad=[i for i,line in enumerate(Path(name).read_text().splitlines(),1) if line.rstrip()!=line]
    print("trailing whitespace:",name,bad[:10] if bad else "none")
'
