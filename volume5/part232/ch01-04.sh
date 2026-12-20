# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 232 — Chapter 1: Rolling Back Registration Together
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager && venv/bin/python -m unittest tests.test_firewall_authorization_transport_integration.TestFirewallAuthorizationTransportIntegration.test_authorization_to_claim_end_to_end_in_temporary_database -v
