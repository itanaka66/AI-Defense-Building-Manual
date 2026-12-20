# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 165 — Chapter 1: Adding expired to the Outbox
# Section: 1.6 Adding State Tests
# Run on: VM 230
# Script 12 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -m unittest tests.test_firewall_authorization_outbox tests.test_firewall_authorization_outbox_state tests.test_firewall_authorization_outbox_migration -v
