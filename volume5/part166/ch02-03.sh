# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 166 — Chapter 2: Adjusting the Tests
# Section: 2.1 Unit Tests
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && venv/bin/python -m unittest -v tests.test_firewall_authorization_transport tests.test_firewall_authorization_transport_integration
