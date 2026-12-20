# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 170 — Chapter 1: Validating the lookup Response
# Section: 1.2 The Validation Function
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_authorization_transport.TestFirewallAuthorizationLookupResponse -v
