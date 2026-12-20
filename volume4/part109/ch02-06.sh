# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 109 — Chapter 2: The Analysis APIs
# Section: 2.3 Tests of /api/v1/wazuh/analyze
# Run on: VM 230
# Script 6 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: all shadow unit tests
# Purpose: regression check after the analysis history principal change
# No changes: test runs only. Production, existing DB and services are not changed

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
