# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 208 — Chapter 1: Test from Authorization to Execution Start
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && sed -i 's/"jti": uuid4().hex,/"jti": hashlib.sha256(uuid4().bytes).hexdigest(),/' tests/test_firewall_claim_gate_e2e.py && ./venv/bin/python -m py_compile tests/test_firewall_claim_gate_e2e.py
