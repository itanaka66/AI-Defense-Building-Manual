# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 165 — Chapter 3: Tests
# Section: 3.2 Unit Tests
# Run on: VM 230
# Script 7 of chapter 3 in this part

cd /opt/ai-defense-manager && venv/bin/python -c 'import ast; from pathlib import Path; ast.parse(Path("tests/test_firewall_authorization_transport.py").read_text()); print("test syntax OK")' && venv/bin/python -m unittest -v tests.test_firewall_authorization_transport tests.test_firewall_authorization_transport_integration
