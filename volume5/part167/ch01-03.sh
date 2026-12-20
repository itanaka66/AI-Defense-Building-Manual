# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 167 — Chapter 1: Building the CLI
# Section: 1.2 Writing the CLI
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && venv/bin/python -m py_compile app/cli/firewall_authorization_transport.py && venv/bin/python -m unittest tests.test_firewall_authorization_transport tests.test_firewall_authorization_transport_integration
