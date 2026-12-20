# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 240 — Chapter 2: Compatibility Tests
# Run on: VM 230
# Script 6 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest discover -s tests -p 'test_*.py'
