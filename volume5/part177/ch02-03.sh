# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 177 — Chapter 2: Adding Them to DB Initialization
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest discover -s tests -p 'test_execution_gateway.py' -k database_initialization -v
