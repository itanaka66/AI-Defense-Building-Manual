# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 250 — Chapter 3: Remaining Claims Unchanged
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager && venv/bin/python -m unittest tests.test_firewall_claim_transport tests.test_firewall_inspect_evidence tests.test_firewall_inspect_evidence_store tests.test_firewall_inspect_cross_system tests.test_firewall_inspect_worker tests.test_firewall_claim_transport_integration -v
