# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 249 — Chapter 3: Tests
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager && venv/bin/python -m unittest tests.test_firewall_claim_transport tests.test_firewall_inspect_evidence tests.test_firewall_inspect_evidence_store tests.test_firewall_inspect_attempt tests.test_firewall_claim_transport_integration -v
