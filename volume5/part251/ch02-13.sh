# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 251 — Chapter 2: Separating the Authorization DB
# Run on: VM 230
# Script 13 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_authorization_transport tests.test_firewall_authorization_transport_integration tests.test_firewall_authorization_transport_cli -v
