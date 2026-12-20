# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 201 — Chapter 4: Tests and the Service User
# Run on: VM 230
# Script 2 of chapter 4 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest discover -s tests -p 'test_*.py' -v
