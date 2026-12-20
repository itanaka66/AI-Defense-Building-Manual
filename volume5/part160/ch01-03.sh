# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 160 — Chapter 1: The Outbox Module
# Section: 1.2 Writing the Module
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m py_compile app/services/firewall_authorization_outbox.py && stat -c '%F %a %U:%G %s bytes %n' app/services/firewall_authorization_outbox.py
