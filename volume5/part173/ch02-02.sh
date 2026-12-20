# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 173 — Chapter 2: Tests
# Section: 2.1 Unit Tests
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && venv/bin/python -m py_compile app/services/firewall_authorization_transport.py tests/test_firewall_authorization_transport.py && venv/bin/python -m unittest -v tests.test_firewall_authorization_transport
