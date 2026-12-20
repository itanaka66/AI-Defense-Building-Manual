# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 202 — Chapter 2: End-to-End Test from Authorization to Right
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest discover -s tests -p 'test_*.py' -v
