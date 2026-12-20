# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 170 — Chapter 3: Tests
# Section: 3.1 Authorization ID and lookup over SSH
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_authorization_transport.TestFirewallAuthorizationTokenJTI tests.test_firewall_authorization_transport.TestFirewallAuthorizationLookupSSHTransport -v
