# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 248 — Chapter 2: Running the Tests
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && set -o pipefail && venv/bin/python -m unittest discover -s tests -v
