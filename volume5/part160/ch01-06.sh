# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 160 — Chapter 1: The Outbox Module
# Section: 1.3 Creating the Table Without Committing the Transaction
# Run on: VM 230
# Script 6 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from pathlib import Path; p=Path("app/services/firewall_authorization_outbox.py"); lines=p.read_text().splitlines(); assert len(lines)>=39 and "statement += line" in lines[38]; lines[38]="        statement += line + \"\\n\""; p.write_text("\n".join(lines)+"\n"); print(repr(lines[38]))'
