# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 173 — Chapter 2: Tests
# Section: 2.3 All Tests
# Run on: VM 230
# Script 7 of chapter 2 in this part

cd /opt/ai-defense-manager && venv/bin/python -m unittest discover -s tests -p 'test*.py' -v
