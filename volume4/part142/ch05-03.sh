# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 5: The Execution Gateway Tests
# Run on: VM 230
# Script 3 of chapter 5 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the shadow version of the tests against the production code
# Changes: none (uses a temporary test DB)

cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager/venv/lib/python3.12/site-packages:/var/tmp/ai-defense-manager-shadow /var/tmp/aidm-test-venv/bin/python -m pytest -q --tb=short --maxfail=5 /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py
