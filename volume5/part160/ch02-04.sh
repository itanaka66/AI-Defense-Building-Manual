# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 160 — Chapter 2: Tests and DB Initialization
# Section: 2.2 Adding It to DB Initialization
# Run on: VM 230
# Script 4 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m py_compile app/services/analysis_history.py app/services/firewall_authorization_outbox.py
