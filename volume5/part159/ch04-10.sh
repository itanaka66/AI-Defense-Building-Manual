# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 159 — Chapter 4: Separating the Approver from the Executor
# Section: 4.2 Adjusting the Tests
# Run on: VM 230
# Script 10 of chapter 4 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_execution_authorization_claim tests.test_execution_gateway -v
