# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 174 — Chapter 2: Authorizations That Expired on LXC401
# Section: 2.3 Adding Tests for the expired Response
# Run on: VM 230
# Script 8 of chapter 2 in this part

cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager ./.test-venv/bin/pytest -q tests/test_firewall_authorization_transport.py
