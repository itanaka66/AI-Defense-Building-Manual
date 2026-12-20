# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 174 — Chapter 2: Authorizations That Expired on LXC401
# Section: 2.2 Adjusting the Tests
# Run on: VM 230
# Script 5 of chapter 2 in this part

cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager ./.test-venv/bin/pytest -q tests/test_firewall_authorization_transport.py
