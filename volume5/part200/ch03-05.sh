# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 200 — Chapter 3: Adjusting the Tests
# Section: 3.1 Tests with a Real SQLite DB
# Run on: VM 230
# Script 5 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_authorization_transport_integration -v
