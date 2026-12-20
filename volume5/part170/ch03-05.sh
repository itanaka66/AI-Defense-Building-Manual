# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 170 — Chapter 3: Tests
# Section: 3.2 Taking Out unknown Entries
# Run on: VM 230
# Script 5 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_authorization_outbox_state -v
