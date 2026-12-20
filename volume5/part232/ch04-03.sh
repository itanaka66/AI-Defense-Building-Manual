# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 232 — Chapter 4: Reconciling Authorizations with an Unknown Response
# Run on: VM 230
# Script 3 of chapter 4 in this part

cd /opt/ai-defense-manager && /opt/ai-defense-manager/venv/bin/python3 -m unittest -v tests.test_firewall_authorization_outbox tests.test_firewall_authorization_outbox_state tests.test_firewall_authorization_transport tests.test_firewall_authorization_transport_integration tests.test_firewall_claim_outbox tests.test_firewall_claim_transport tests.test_firewall_claim_transport_integration
