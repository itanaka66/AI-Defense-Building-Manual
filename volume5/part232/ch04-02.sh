# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 232 — Chapter 4: Reconciling Authorizations with an Unknown Response
# Run on: VM 230
# Script 2 of chapter 4 in this part

cd /opt/ai-defense-manager && /opt/ai-defense-manager/venv/bin/python3 -m unittest -v tests.test_firewall_authorization_transport_integration.TestFirewallAuthorizationTransportIntegration.test_reconcile_authorized_registers_and_enqueues_claim tests.test_firewall_authorization_transport_integration.TestFirewallAuthorizationTransportIntegration.test_reconcile_expired_marks_authorization_expired tests.test_firewall_authorization_transport_integration.TestFirewallAuthorizationTransportIntegration.test_reconcile_invalid_lookup_or_digest_keeps_unknown
