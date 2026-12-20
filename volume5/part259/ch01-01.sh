# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 259 — Chapter 1: Worker Tests
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_inspect_worker tests.test_firewall_claim_gate_e2e -v
