# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 230 — Chapter 1: Checking the Keys and Files
# Run on: VM 230
# Script 3 of chapter 1 in this part

stat -c '%n | owner=%U:%G | mode=%a | size=%s bytes | type=%F' app/core/config.py app/services/firewall_authorization_transport.py tests/test_firewall_authorization_transport.py tests/test_firewall_authorization_transport_integration.py /etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pub && sha256sum app/core/config.py app/services/firewall_authorization_transport.py tests/test_firewall_authorization_transport.py tests/test_firewall_authorization_transport_integration.py /etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pub
