# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 178 — Chapter 1: Table Tests
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m py_compile tests/test_firewall_lifecycle.py && ./venv/bin/python -m unittest -v tests.test_firewall_lifecycle
