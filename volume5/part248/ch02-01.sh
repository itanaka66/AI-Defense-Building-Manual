# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 248 — Chapter 2: Running the Tests
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && set -o pipefail && venv/bin/python -m py_compile app/services/firewall_inspect_evidence_store.py tests/test_firewall_inspect_evidence_store.py tests/test_firewall_claim_gate_e2e.py tests/test_firewall_execution_claim_gate.py && venv/bin/python -m unittest tests.test_firewall_inspect_evidence_store tests.test_firewall_execution_claim_gate tests.test_firewall_claim_gate_e2e -v
