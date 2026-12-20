# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 160 — Chapter 1: The Outbox Module
# Section: 1.3 Creating the Table Without Committing the Transaction
# Run on: VM 230
# Script 5 of chapter 1 in this part

cd /opt/ai-defense-manager && cp -a app/services/firewall_authorization_outbox.py app/services/firewall_authorization_outbox.py.pre-newline-fix-20261212 && ./venv/bin/python -c 'from pathlib import Path; p=Path("app/services/firewall_authorization_outbox.py"); s=p.read_text(); old="statement += line + \"\\\\\\\\n\""; new="statement += line + \"\\\\n\""; assert s.count(old)==1, "Expected exactly one escaped-newline expression"; p.write_text(s.replace(old,new,1)); print("Corrected SQL statement line separator")'
