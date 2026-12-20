# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 165 — Chapter 1: Adding expired to the Outbox
# Section: 1.4 A Function That Migrates the Existing Table
# Run on: VM 230
# Script 7 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c "from pathlib import Path; p=Path('app/services/firewall_authorization_outbox.py'); s=p.read_text(); old='statement += line + \"\\\\\\\\n\"'; new='statement += line + \"\\\\n\"'; assert s.count(old)==1, 'Expected exactly one escaped newline expression'; p.write_text(s.replace(old,new,1)); print('SQL statement newline corrected')"
