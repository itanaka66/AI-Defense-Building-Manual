# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 168 — Chapter 1: Adding unknown to the Outbox
# Section: 1.1 Table Constraint and Migration Condition
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest -v tests.test_firewall_authorization_outbox tests.test_firewall_authorization_outbox_state tests.test_firewall_authorization_outbox_migration
