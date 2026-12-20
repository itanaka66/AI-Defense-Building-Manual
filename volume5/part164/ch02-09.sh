# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 164 — Chapter 2: The Sending Process
# Section: 2.4 Integration Tests
# Run on: VM 230
# Script 9 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_authorization_transport_integration -v
