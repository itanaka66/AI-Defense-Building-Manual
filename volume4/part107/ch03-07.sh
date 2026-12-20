# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 107 — Chapter 3: Judging Verification Independence by the Executor's Principal ID
# Section: 3.3 API Integration Tests
# Run on: VM 230
# Script 7 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: all shadow tests
# Purpose: confirm overall regression from the principal judgment change
# Test runs only: no source, DB or production service changes

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
