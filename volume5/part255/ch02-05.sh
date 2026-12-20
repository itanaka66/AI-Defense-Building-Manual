# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 255 — Chapter 2: The Worker and inspect Paths
# Run on: VM 230
# Script 5 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest -v tests.test_firewall_inspect_evidence tests.test_firewall_inspect_evidence_store tests.test_firewall_inspect_worker tests.test_firewall_claim_transport
