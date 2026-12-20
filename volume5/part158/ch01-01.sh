# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 158 — Chapter 1: How the Tests Are Run
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_action_approval tests.test_action_approval_principal tests.test_approval_integration -v
