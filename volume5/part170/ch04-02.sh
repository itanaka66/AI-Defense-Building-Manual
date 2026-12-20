# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 170 — Chapter 4: Validating Input Before SSH
# Run on: VM 230
# Script 2 of chapter 4 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m py_compile app/services/firewall_authorization_transport.py tests/test_firewall_authorization_transport.py && ./venv/bin/python -m unittest tests.test_firewall_authorization_transport.TestFirewallAuthorizationLookupSSHTransport tests.test_firewall_authorization_transport.TestReconcileUnknownOutboxIntegration -v
