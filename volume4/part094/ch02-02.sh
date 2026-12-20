# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 94 — Chapter 2: Building It
# Section: 2.2 Existing Tests
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python -m unittest -v \
  tests.test_security_analysis_orchestrator \
  tests.test_security_analysis_api \
  tests.test_wazuh_api_edges
