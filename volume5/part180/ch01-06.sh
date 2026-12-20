# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 180 — Chapter 1: Preparing the Test Authorizations
# Section: 1.2 State Management Tests
# Run on: VM 230
# Script 6 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_authorization_outbox_state -v
