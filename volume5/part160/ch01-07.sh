# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 160 — Chapter 1: The Outbox Module
# Section: 1.3 Creating the Table Without Committing the Transaction
# Run on: VM 230
# Script 7 of chapter 1 in this part

cd /opt/ai-defense-manager && sed -n '37,41p' app/services/firewall_authorization_outbox.py && ./venv/bin/python -m py_compile app/services/firewall_authorization_outbox.py
