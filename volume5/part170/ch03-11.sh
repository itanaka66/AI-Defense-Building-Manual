# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 170 — Chapter 3: Tests
# Section: 3.4 Integration Tests with Real SQLite
# Run on: VM 230
# Script 11 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_authorization_outbox_state tests.test_firewall_authorization_transport -v
