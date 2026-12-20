# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 179 — Chapter 1: States in the Lookup Response
# Section: 1.2 Fixing
# Run on: VM 230
# Script 5 of chapter 1 in this part

cd /opt/ai-defense-manager && venv/bin/python -m py_compile app/services/firewall_authorization_transport.py && venv/bin/python -m unittest discover -s tests -v
