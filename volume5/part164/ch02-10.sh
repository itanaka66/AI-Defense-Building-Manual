# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 164 — Chapter 2: The Sending Process
# Section: 2.5 All Tests
# Run on: VM 230
# Script 10 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_authorization_outbox tests.test_firewall_authorization_outbox_state tests.test_firewall_authorization_transport -v
