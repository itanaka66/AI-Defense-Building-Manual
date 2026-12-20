# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 170 — Chapter 4: Validating Input Before SSH
# Run on: VM 230
# Script 3 of chapter 4 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_authorization_outbox_state tests.test_firewall_authorization_transport -v
