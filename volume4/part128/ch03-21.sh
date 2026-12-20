# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 128 — Chapter 3: Tests That Can Be Moved As Is
# Section: 3.10 The Security Analysis Orchestrator
# Run on: VM 230
# Script 21 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root (tests run as ai-defense)
# Purpose: check the 6 security analysis orchestrator tests
# Changes: none

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python \
  -m unittest discover \
  -s /var/tmp/ai-defense-manager-shadow/tests \
  -t /var/tmp/ai-defense-manager-shadow \
  -p 'test_security_analysis_orchestrator.py' -v
