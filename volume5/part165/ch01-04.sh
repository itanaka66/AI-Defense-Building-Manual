# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 165 — Chapter 1: Adding expired to the Outbox
# Section: 1.3 Changing the Table Constraint
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c "from pathlib import Path; p=Path('app/services/firewall_authorization_outbox.py'); s=p.read_text(); old=\"CHECK(status IN ('pending', 'registered'))\"; new=\"CHECK(status IN ('pending', 'registered', 'expired'))\"; assert s.count(old)==1, 'Expected exactly one legacy schema constraint'; p.write_text(s.replace(old,new,1)); print('SCHEMA status constraint updated')"
