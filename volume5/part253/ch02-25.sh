# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 253 — Chapter 2: Making Tests Use Explicit Settings
# Run on: VM 230
# Script 25 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_inspect_evidence tests.test_firewall_inspect_evidence_store tests.test_firewall_claim_transport tests.test_firewall_claim_transport_cli tests.test_firewall_claim_transport_integration tests.test_firewall_inspect_worker tests.test_firewall_inspect_cross_system tests.test_firewall_execution_claim_gate tests.test_firewall_claim_gate_e2e -v
