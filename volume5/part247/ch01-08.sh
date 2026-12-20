# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 247 — Chapter 1: Adding the Evidence Check
# Section: 1.1 Evidence with the Set Absent
# Run on: VM 230
# Script 8 of chapter 1 in this part

cd /opt/ai-defense-manager && venv/bin/python -m unittest -v tests.test_firewall_inspect_evidence tests.test_firewall_inspect_evidence_store tests.test_firewall_execution_claim_gate tests.test_firewall_claim_transport tests.test_firewall_claim_transport_integration
