# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 158 — Chapter 3: Fixing the Tests
# Section: 3.3 Running the Tests
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_action_approval tests.test_action_approval_principal tests.test_approval_integration -v
