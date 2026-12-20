# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 127 — Chapter 3: Analysis History Policy Tests
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: regression check of the analysis history policy and principal identification
# Changes: none

cd /var/tmp/ai-defense-manager-shadow || exit 1
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_analysis_history_policy \
  tests.test_analysis_identity_api -v
