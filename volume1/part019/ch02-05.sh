# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 2: Sending Only Six Fields to the LLM
# Section: 2.4 Checking by Running It (Mock)
# Run on: ai-defense-manager VM 230 (root)
# Script 5 of chapter 2 in this part

cd /opt/ai-defense-manager && find . -maxdepth 3 -type f \( -name 'test_*.py' -o -name '*_test.py' \) -not -path './venv/*' -print | sort
