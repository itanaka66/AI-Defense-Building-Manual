# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 252 — Chapter 1: Signer
# Run on: VM 230
# Script 5 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_authorization_signer tests.test_firewall_authorization_transport tests.test_firewall_authorization_transport_integration tests.test_firewall_authorization_transport_cli tests.test_analysis_approval_authorization_e2e -v
