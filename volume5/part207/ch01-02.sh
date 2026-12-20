# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 207 — Chapter 1: Adding the Gate
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && diff -u app/services/execution_gateway.py.pre-firewall-claim-gate app/services/execution_gateway.py; test ${PIPESTATUS[0]} -le 1
