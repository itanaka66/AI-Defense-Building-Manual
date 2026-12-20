# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 248 — Chapter 2: Running the Tests
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && set -o pipefail && venv/bin/python -m unittest tests.test_firewall_inspect_evidence tests.test_firewall_claim_transport tests.test_firewall_claim_transport_integration tests.test_firewall_claim_transport_cli tests.test_execution_gateway -v
