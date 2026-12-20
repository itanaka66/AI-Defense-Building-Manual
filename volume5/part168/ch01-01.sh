# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 168 — Chapter 1: Adding unknown to the Outbox
# Section: 1.1 Table Constraint and Migration Condition
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c "from pathlib import Path; p=Path('app/services/firewall_authorization_outbox.py'); lines=p.read_text().splitlines(keepends=True); out=[]; a=b=0
for line in lines:
    if 'CHECK(status IN (' in line and \"'pending'\" in line and \"'registered'\" in line and \"'expired'\" in line:
        line='        CHECK(status IN (\\'pending\\', \\'unknown\\', \\'registered\\', \\'expired\\')),\\n'; a+=1
    if line.strip() == 'if \"\\'expired\\'\" in table_sql.lower():':
        line='    if \"\\'unknown\\'\" in table_sql.lower() and \"\\'expired\\'\" in table_sql.lower():\\n'; b+=1
    out.append(line)
assert (a,b)==(2,1), (a,b)
p.write_text(''.join(out)); print('UPDATED', a, b)"
