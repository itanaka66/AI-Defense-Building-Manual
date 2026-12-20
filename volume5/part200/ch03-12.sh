# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 200 — Chapter 3: Adjusting the Tests
# Section: 3.3 Rollback Test
# Run on: VM 230
# Script 12 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_authorization_transport tests.test_firewall_authorization_transport_integration -v
